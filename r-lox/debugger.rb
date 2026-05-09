# frozen_string_literal: true

require_relative 'interpreter'

class Debugger < Interpreter
  def initialize(source)
    super()
    @source_lines = source.lines
    @tty = File.open('/dev/tty', 'r+')
  end

  def execute(statement)
    source_line = @source_lines[statement.line - 1]&.rstrip
    @tty.print "[line #{statement.line}] #{source_line}\n(n)ext > "
    @tty.flush
    loop do
      input = @tty.gets&.chomp&.strip
      break if ['n', ''].include?(input)

      @tty.print "Unknown command '#{input}'. Use 'n' to step > "
      @tty.flush
    end
    super
  end
end
