require_relative 'r-lox/scanner'
require_relative 'r-lox/parser'
require_relative 'r-lox/interpreter'

def run(source)
  tokens = Scanner.new(source).scan
  statements = Parser.new(tokens).parse
  Interpreter.new.interpret(statements)
end

def main
  if $stdin.tty?
    while (line = $stdin.gets)
      run(line)
    end
  else
    run($stdin.read)
  end
end

main
