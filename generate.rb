#!/usr/bin/env ruby
# frozen_string_literal: true

# Tech Docs static-site generator.
# Reads every data/*.yml device file and renders site/index.html.
# Usage: ruby generate.rb

require "yaml"
require "erb"
require "cgi"
require "fileutils"

ROOT     = __dir__
DATA_DIR = File.join(ROOT, "data")
OUT_DIR  = File.join(ROOT, "site")

def h(text)
  CGI.escape_html(text.to_s)
end

# Split "R1(config-if)# ip address ..." into [prompt, command] so the
# prompt can be styled separately. Returns [nil, cmd] when no prompt.
def split_prompt(cmd)
  if (m = cmd.match(/\A(\S+(?:\([^)]*\))?[#>])\s+(.+)\z/))
    [m[1], m[2]]
  else
    [nil, cmd]
  end
end

# Build the lowercase blob an entry is matched against while searching.
# Expandable entries carry extra prose in meta/examples that flat
# cmd/desc entries don't have, so it all needs folding in here too.
def search_blob(e, grp, sec)
  parts = [e["cmd"], e["desc"], grp["title"], sec["title"]]
  (e["meta"] || []).each { |m| parts.push(m["label"], m["value"]) }
  (e["examples"] || []).each { |ex| parts.push(ex["code"], ex["result"], ex["note"]) }
  parts.compact.join(" ")
end

PARTIALS_DIR = File.join(ROOT, "partials")

# Shared pieces (theme CSS, sidebar) used by every generated page, so the
# sidebar on the Notes page can never drift from the one on the home page.
def partial(name, locals = {})
  src = File.read(File.join(PARTIALS_DIR, name))
  return src unless name.end_with?(".erb")
  ERB.new(src, trim_mode: "-").result_with_hash(locals)
end

# Only touch a page when its HTML actually changed. The sidebar's "Last
# Updated" date comes from file modification times (bin/techdocs-last-updated.sh),
# so rewriting identical output would make a no-op rebuild look like an update.
def write_if_changed(path, html)
  return false if File.exist?(path) && File.read(path) == html
  File.write(path, html)
  true
end

devices = Dir[File.join(DATA_DIR, "*.yml")].map { |f| YAML.load_file(f) }
abort "No device files found in #{DATA_DIR}" if devices.empty?
devices.sort_by! { |d| d["order"] || 99 }

command_count = devices.sum do |d|
  (d["sections"] || []).sum { |s| (s["groups"] || []).sum { |g| (g["entries"] || []).length } }
end

template = ERB.new(File.read(File.join(ROOT, "template.html.erb")), trim_mode: "-")
html = template.result(binding)

FileUtils.mkdir_p(OUT_DIR)
out_file = File.join(OUT_DIR, "index.html")
write_if_changed(out_file, html)

# Notes page: the sidebar + page shell are generated here; the notes
# themselves load at view time from site/notes/data/notes.json, which the
# vault (techdocs-uploader.js) rewrites whenever a note is added or deleted.
notes_template = ERB.new(File.read(File.join(ROOT, "notes.html.erb")), trim_mode: "-")
notes_dir = File.join(OUT_DIR, "notes")
FileUtils.mkdir_p(notes_dir)
write_if_changed(File.join(notes_dir, "index.html"), notes_template.result(binding))

puts "Generated #{out_file}"
puts "Generated #{File.join(notes_dir, 'index.html')}"
puts "  devices:  #{devices.map { |d| d['name'] }.join(', ')}"
puts "  commands: #{command_count}"
