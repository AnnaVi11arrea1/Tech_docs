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
File.write(out_file, html)

puts "Generated #{out_file}"
puts "  devices:  #{devices.map { |d| d['name'] }.join(', ')}"
puts "  commands: #{command_count}"
