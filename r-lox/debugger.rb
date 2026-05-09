# frozen_string_literal: true

require_relative 'interpreter'

class Debugger < Interpreter
  def initialize(source)
    super()
    @source_lines = source.lines
    @call_stack = [{ name: '<main>', args: {}, line: nil }]
  end

  def interpret(statements)
    File.open('/dev/tty', 'r+') do |tty|
      @tty = tty
      super
    end
  end

  def execute(statement)
    @call_stack.last[:line] = statement.line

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

      case input
      when 'l', 'list'
        print_source_context(@call_stack.last[:line])
      when 'h', 'help'
        print_help
      else
        @tty.puts "Unknown command '#{input}'. Type 'h' for help."
      end
      @tty.print '(n)ext > '
      @tty.flush
    end
    super
  end

  CONTEXT_LINES = 5

  private

  def print_source_context(current_line)
    return @tty.puts '  (no source available)' if current_line.nil?

    first = [current_line - CONTEXT_LINES, 1].max
    last  = [current_line + CONTEXT_LINES, @source_lines.length].min
    width = last.to_s.length

    (first..last).each do |n|
      marker = n == current_line ? '=>' : '  '
      @tty.puts "  #{marker} #{n.to_s.rjust(width)}  #{@source_lines[n - 1]&.rstrip}"
    end
  end

  def print_variables
    vars = @environment.current_variables
    return if vars.empty?

    @tty.puts '  Variables:'
    vars.each { |name, value| @tty.puts "    #{name} = #{debug_value(value)}" }
  end

  def print_help
    @tty.puts '  Commands:'
    @tty.puts '    n, <enter>  Step to the next statement'
    @tty.puts '    l, list     Show source context and call stack'
    @tty.puts '    h, help     Show this help message'
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
