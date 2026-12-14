# frozen_string_literal: true

require 'open3'

# Builds assets/logo.svg from the unchanged RuboCop helmet and a gear with a play button, and renders assets/logo.png.
class Logo
  HELMET = 'assets/rubocop-logo.svg'
  DARK = '#17191c'
  RED = '#eb1c23'
  TEETH = 12
  GEAR = { cx: 388, cy: 256, radius: 62, tooth_width: 22 }.freeze

  def initialize(root: Dir.pwd)
    @root = root
  end

  def svg
    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512" role="img" aria-labelledby="title description">
        <title id="title">rubocop-github-actions logo</title>
        <desc id="description">RuboCop's helmet beside a gear with a play button, the symbol of a workflow.</desc>
        <rect width="512" height="512" fill="#fff"/>
        <svg x="14" y="131" width="250" height="250" viewBox="-9.46 0 121.6 121.6">
          #{helmet_paths.join("\n    ")}
        </svg>
        #{gear}
      </svg>
    SVG
  end

  def write(png: true)
    File.write(path('assets/logo.svg'), svg)
    render_png if png
  end

  private

  def path(relative)
    File.join(@root, relative)
  end

  def helmet_paths
    File.read(path(HELMET)).scan(%r{<path( class="visor")? d="([^"]+)"/>}).map do |visor, data|
      %(<path fill="#{visor ? RED : '#151515'}" d="#{data}"/>)
    end
  end

  def gear
    [ring, hub, face, play].join("\n    ")
  end

  def ring
    tooth = 2 * Math::PI * GEAR[:radius] / (TEETH * 2)
    dashes = format('%<tooth>.2f %<tooth>.2f', tooth: tooth)
    offset = format('%<offset>.2f', offset: -tooth / 2)
    %(<circle cx="#{GEAR[:cx]}" cy="#{GEAR[:cy]}" r="#{GEAR[:radius]}" fill="none" stroke="#{DARK}" ) +
      %(stroke-width="#{GEAR[:tooth_width]}" stroke-dasharray="#{dashes}" stroke-dashoffset="#{offset}"/>)
  end

  def hub
    %(<circle cx="#{GEAR[:cx]}" cy="#{GEAR[:cy]}" r="56" fill="#{DARK}"/>)
  end

  def face
    %(<circle cx="#{GEAR[:cx]}" cy="#{GEAR[:cy]}" r="40" fill="#fff"/>)
  end

  def play
    x = GEAR[:cx]
    y = GEAR[:cy]
    %(<path d="M#{x - 10} #{y - 22} L#{x + 20} #{y} L#{x - 10} #{y + 22} Z" fill="#{RED}"/>)
  end

  def render_png
    _, error, status = Open3.capture3('rsvg-convert', path('assets/logo.svg'), '-o', path('assets/logo.png'))
    raise "rsvg-convert failed: #{error}" unless status.success?
  end
end
