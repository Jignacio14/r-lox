# frozen_string_literal: true

require_relative 'interpreter'

class Debugger < Interpreter
  Frame = Struct.new(:name, :args, :line)

  CONTEXT_LINES = 5

  def initialize(source)
    super()
    @source_lines = source.lines
    @call_stack   = [Frame.new('<main>', {}, nil)]
    @continue     = false
    @breakpoints  = Set.new
  end

  def interpret(statements)
    File.open('/dev/tty', 'r+') do |tty|
      @tty = tty
      super
    end
  end

  def execute(statement)
    @call_stack.last.line = statement.line

    if @continue
      return super unless @breakpoints.include?(statement.line)

      @continue = false
      @tty.puts "Breakpoint hit at line #{statement.line}"
    end

    print_current_line(statement.line)
    print_variables
    wait_for_command
    super
  end

  private

  def invoke_function(callee, arguments)
    return super unless callee.is_a?(LoxFunction)

    args_map = callee.declaration.parameters.zip(arguments).to_h { |param, val| [param.lexeme, val] }
    @call_stack.push(Frame.new(callee.declaration.name.lexeme, args_map, nil))
    begin
      super
    ensure
      @call_stack.pop
    end
  end

  def print_current_line(line)
    if line.nil?
      @tty.puts '[line ?] (unknown source line)'
    else
      @tty.puts "[line #{line}] #{@source_lines[line - 1]&.rstrip}"
    end
  end

  def wait_for_command
    prompt
    loop do
      raw = @tty.gets&.chomp&.strip
      cmd, *args = raw&.split

      case cmd
      when nil, 'n'
        break
      when 'c', 'continue'
        @continue = true
        break
      when 'b', 'break'
        add_breakpoint(args.first)
      when 'l', 'list'
        print_source_context(@call_stack.last.line)
      when 'h', 'help'
        print_help
      else
        @tty.puts "Unknown command '#{cmd}'. Type 'h' for help."
      end
      prompt
    end
  end

  def prompt
    @tty.print '(n)ext > '
    @tty.flush
  end

  def add_breakpoint(line_str)
    line_num = Integer(line_str)
    @breakpoints << line_num
    @tty.puts "  Breakpoint set at line #{line_num}"
  rescue ArgumentError, TypeError
    @tty.puts '  Usage: b <line_number>'
  end

  def print_source_context(current_line)
    return @tty.puts '  (no source available)' if current_line.nil?

    first = [current_line - CONTEXT_LINES, 1].max
    last  = [current_line + CONTEXT_LINES, @source_lines.length].min
    width = last.to_s.length

    (first..last).each do |n|
      marker = if n == current_line && @breakpoints.include?(n)
                 'B>'
               elsif n == current_line
                 '=>'
               elsif @breakpoints.include?(n)
                 'B '
               else
                 '  '
               end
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
    @tty.puts '    n, <enter>     Step to the next statement'
    @tty.puts '    c, continue    Run until finished or next breakpoint'
    @tty.puts '    b, break <ln>  Set a breakpoint at line <ln>'
    @tty.puts '    l, list        Show source context and breakpoints'
    @tty.puts '    h, help        Show this help message'
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
