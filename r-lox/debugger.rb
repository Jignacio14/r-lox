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
      break if break_command?(cmd, args)

      prompt
    end
  end

  def break_command?(cmd, args)
    case cmd
    when nil, 'n', 'next' then return true
    when 'c', 'continue'
      @continue = true
      return true
    when 'q', 'quit'                then exit(0)
    when 'b', 'break'               then add_breakpoint(args.first)
    when 'd', 'delete'              then remove_breakpoint(args.first)
    when 'i', 'info'                then handle_info(args.first)
    when 'l', 'list'                then print_source_context(@call_stack.last.line)
    when 'bt', 'backtrace', 'where' then print_backtrace
    when 'h', 'help'                then print_help
    else @tty.puts "Unknown command '#{cmd}'. Type 'h' for help."
    end
    false
  end

  def prompt
    @tty.print '(n)ext > '
    @tty.flush
  end

  def handle_info(subcmd)
    case subcmd
    when 'b', 'breakpoints'
      print_breakpoints
    else
      @tty.puts "  Unknown info command. Try 'info breakpoints'."
    end
  end

  def add_breakpoint(line_str)
    line_num = Integer(line_str)
    @breakpoints << line_num
    @tty.puts "  Breakpoint set at line #{line_num}"
  rescue ArgumentError, TypeError
    @tty.puts '  Usage: break <line>'
  end

  def remove_breakpoint(line_str)
    line_num = Integer(line_str)
    if @breakpoints.delete?(line_num)
      @tty.puts "  Breakpoint at line #{line_num} removed"
    else
      @tty.puts "  No breakpoint at line #{line_num}"
    end
  rescue ArgumentError, TypeError
    @tty.puts '  Usage: delete <line>'
  end

  def print_breakpoints
    if @breakpoints.empty?
      @tty.puts '  No breakpoints set'
    else
      @tty.puts '  Breakpoints:'
      @breakpoints.sort.each { |ln| @tty.puts "    line #{ln}  #{@source_lines[ln - 1]&.rstrip}" }
    end
  end

  def print_backtrace
    @tty.puts '  Backtrace:'
    @call_stack.reverse.each_with_index do |frame, index|
      location = frame.line ? " at line #{frame.line}" : ''
      args_str = frame.args.map { |k, v| "#{k}=#{debug_value(v)}" }.join(', ')
      label    = args_str.empty? ? frame.name : "#{frame.name}(#{args_str})"
      @tty.puts "    ##{index}  #{label}#{location}"
    end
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
    @tty.puts '    n, next              Step to the next statement'
    @tty.puts '    c, continue          Run until finished or next breakpoint'
    @tty.puts '    b, break <line>      Set a breakpoint at <line>'
    @tty.puts '    d, delete <line>     Remove the breakpoint at <line>'
    @tty.puts '    i b, info breakpoints  List all breakpoints'
    @tty.puts '    l, list              Show source code around current line'
    @tty.puts '    bt, backtrace, where Show the call stack'
    @tty.puts '    q, quit              Exit the debugger'
    @tty.puts '    h, help              Show this help message'
  end

  def debug_value(value)
    return "<fn #{value.declaration.name.lexeme}>" if value.is_a?(LoxFunction)

    rlox_to_string(value)
  end
end
