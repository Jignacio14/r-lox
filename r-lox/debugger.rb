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
    @tty.puts "[line #{statement.line}] #{source_line}"
    print_variables
    @tty.print '(n)ext > '
    @tty.flush
    loop do
      input = @tty.gets&.chomp&.strip
      break if ['n', ''].include?(input)

      @tty.print "Unknown command '#{input}'. Use 'n' to step > "
      @tty.flush
    end
    super
  end

  private

  def print_variables
    vars = @environment.current_variables
    return if vars.empty?

    @tty.puts '  Variables:'
    vars.each { |name, value| @tty.puts "    #{name} = #{debug_value(value)}" }
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
