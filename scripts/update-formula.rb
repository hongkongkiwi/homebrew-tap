#!/usr/bin/env ruby
# frozen_string_literal: true

# Syncs Formula/<formula>.rb with the latest (or a given) GitHub Release of the
# formula's upstream repository, as listed in sources.yml. Only the version line
# and each target's url and sha256 lines change. A release is used only when its
# checksums file lists every asset the formula installs and each download hashes
# to the listed SHA-256; otherwise the formula is left untouched. Upstreams are
# read through the GitHub API alone, so they may use the SHA-256 object format.
#
# Usage:
#   ruby scripts/update-formula.rb [--check] [FORMULA] [TAG]
#
#   FORMULA  one formula from sources.yml; omit for every formula
#   TAG      a release tag such as v0.5.0; needs FORMULA, omit for the latest release
#   --check  write nothing; exit 1 when a formula is not at its release
#
# Environment:
#   GITHUB_TOKEN   optional, avoids GitHub API rate limits

require "digest"
require "json"
require "net/http"
require "uri"
require "yaml"

ROOT = File.expand_path("..", __dir__)
API = "https://api.github.com/repos"
USAGE = "usage: ruby scripts/update-formula.rb [--check] [FORMULA] [TAG]"

check = ARGV.delete("--check")
formula, tag = ARGV
formula = nil if formula && formula.empty?
tag = nil if tag && tag.empty?
abort USAGE if ARGV.size > 2 || (tag && formula.nil?)
if tag && !tag.match?(/\Av?\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?\z/)
  abort "Invalid release tag: #{tag.inspect}"
end

SOURCES = YAML.safe_load(File.read(File.join(ROOT, "sources.yml"))).fetch("formulas")
files = Dir.glob(File.join(ROOT, "Formula", "*.rb")).map { |path| File.basename(path, ".rb") }.sort
abort "sources.yml has no entry for #{(files - SOURCES.keys).join(", ")}" unless (files - SOURCES.keys).empty?
abort "No Formula/<name>.rb for #{(SOURCES.keys - files).join(", ")}" unless (SOURCES.keys - files).empty?
if formula && !SOURCES.key?(formula)
  known = SOURCES.keys.sort
  abort "Unknown formula #{formula}; sources.yml lists #{known.empty? ? "no formula" : known.join(", ")}"
end

def http_get(url, redirects = 5)
  raise "Too many redirects fetching #{url}" if redirects <= 0

  uri = URI.parse(url)
  req = Net::HTTP::Get.new(uri)
  req["User-Agent"] = "homebrew-tap-updater"
  req["Accept"] = "application/vnd.github+json"
  if (token = ENV["GITHUB_TOKEN"]) && !token.empty? && uri.host == "api.github.com"
    req["Authorization"] = "Bearer #{token}"
  end

  Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
    case (res = http.request(req))
    when Net::HTTPSuccess then res.body
    when Net::HTTPRedirection then http_get(res["location"], redirects - 1)
    else raise "HTTP #{res.code} fetching #{url}: #{res.body.to_s[0, 200]}"
    end
  end
end

def checksums(text)
  text.each_line.each_with_object({}) do |line, sums|
    sha, name = line.strip.split(/\s+/, 2)
    next unless name && sha.match?(/\A[0-9a-fA-F]{64}\z/)
    sums[name.sub(/\A\*/, "").sub(/\A\.\//, "")] = sha.downcase
  end
end

# [target triple, url, sha256] for every asset the formula installs. The release
# must list the asset, its checksums file must name it, and the download must
# hash to the listed value.
def verified_assets(release, source, version)
  repo = source.fetch("upstream")
  tag = release.fetch("tag_name")
  assets = release.fetch("assets")
  sums_name = source.fetch("checksums")
  sums_asset = assets.find { |asset| asset["name"] == sums_name }
  raise "Release #{tag} of #{repo} has no #{sums_name} asset" unless sums_asset
  sums = checksums(http_get(sums_asset.fetch("browser_download_url")))

  source.fetch("assets").map do |triple, pattern|
    name = pattern.sub("{version}", version)
    raise "Release #{tag} of #{repo} has no #{name} asset" unless assets.any? { |asset| asset["name"] == name }
    sha = sums[name]
    raise "#{sums_name} of #{tag} does not list #{name}" unless sha
    url = "https://github.com/#{repo}/releases/download/#{tag}/#{name}"
    actual = Digest::SHA256.hexdigest(http_get(url))
    raise "#{url} hashes to #{actual}, not to the #{sha} in #{sums_name}" unless actual == sha
    [triple, url, sha]
  end
end

def rewritten(text, version, assets, rel)
  text = text.sub(/^([ \t]*)version "[^"]*"/, "\\1version \"#{version}\"")
  assets.each do |triple, url, sha|
    pair = /^[ \t]*url "[^"\n]*-#{Regexp.escape(triple)}\.tar\.gz"[ \t]*\n[ \t]*sha256 "[0-9a-f]{64}"/
    pairs = text.scan(pair)
    raise "#{rel} has #{pairs.size} url/sha256 pairs for #{triple}, expected 1" unless pairs.size == 1
    text = text.sub(pair) do |block|
      block.sub(/url "[^"]*"/, "url \"#{url}\"").sub(/sha256 "[^"]*"/, "sha256 \"#{sha}\"")
    end
  end
  urls = text.scan(%r{^[ \t]*url "https://github\.com/[^"\n]+/releases/download/}).size
  raise "#{rel} has #{urls} release URLs, sources.yml lists #{assets.size}" unless urls == assets.size
  text
end

# Prints what it found, rewrites the formula unless checking, and returns whether
# the formula differs from the release.
def sync(name, tag, check)
  source = SOURCES.fetch(name)
  rel = "Formula/#{name}.rb"
  path = File.join(ROOT, rel)
  text = File.read(path)
  current = text[/^[ \t]*version "([^"]*)"/, 1]
  raise "#{rel} has no version line" unless current
  repo = source.fetch("upstream")

  begin
    url = tag ? "#{API}/#{repo}/releases/tags/#{tag}" : "#{API}/#{repo}/releases/latest"
    release = JSON.parse(http_get(url))
  rescue RuntimeError => e
    raise if tag || !e.message.start_with?("HTTP 404")
    warn "No published GitHub Release for #{repo} yet; keeping #{rel}"
    return false
  end
  tag_name = release.fetch("tag_name")
  version = tag_name.sub(/\Av/, "")
  unless version.match?(/\A\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?\z/)
    raise "Unsupported release tag #{tag_name.inspect} in #{repo}"
  end

  updated = rewritten(text, version, verified_assets(release, source, version), rel)
  if updated == text
    puts "#{name} #{version} is up to date"
    return false
  end

  unless check
    tmp = "#{path}.#{Process.pid}.tmp"
    begin
      File.write(tmp, updated)
      system("ruby", "-c", tmp) || raise("#{rel} failed the Ruby syntax check")
      File.rename(tmp, path)
    ensure
      File.delete(tmp) if File.exist?(tmp)
    end
  end
  puts "#{name} #{current} -> #{version}: #{check ? "#{rel} is outdated" : "#{rel} updated"}"
  true
end

failed = false
outdated = false
(formula ? [formula] : SOURCES.keys.sort).each do |name|
  begin
    outdated = true if sync(name, tag, check)
  rescue StandardError => e
    warn "#{name}: #{e.message}"
    failed = true
  end
end
exit 1 if failed || (check && outdated)
