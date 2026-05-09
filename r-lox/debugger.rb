# frozen_string_literal: true

require_relative 'interpreter'

class Debugger < Interpreter
  def initialize(source)
    super()
    @source_lines = source.lines
  end

  def interpret(statements)
    File.open('/dev/tty', 'r+') do |tty|
      @tty = tty
      super
    end
  end

  def execute(statement)
    if statement.line.nil?
      @tty.puts '[line ?] (unknown source line)'
    else
      source_line = @source_lines[statement.line - 1]&.rstrip
      @tty.puts "[line #{statement.line}] #{source_line}"
    end
    print_variables
    @tty.print '(n)ext > '
    @tty.flush
    loop do
      input = @tty.gets&.chomp&.strip
      break if ['n', ''].include?(input)

      if %w[h help].include?(input)
        print_help
        @tty.print '(n)ext > '
        @tty.flush
        next
      end

      @tty.print "Unknown command '#{input}'. Type 'h' for help > "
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

  def print_help
    @tty.puts '  Commands:'
    @tty.puts '    n, <enter>  Step to the next statement'
    @tty.puts '    h, help     Show this help message'
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
