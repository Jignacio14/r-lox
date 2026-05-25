class Environment
  def initialize(enclosing: nil)
    @values = {}
    @enclosing = enclosing
  end

  def define(name, value)
    @values[name] = value
  end

  def get(name)
    return @values[name] if @values.key?(name)
    return @enclosing.get(name) if @enclosing

    raise "Undefined variable '#{name}'."
  end

  def locals
    @values.dup
  end

  def assign(name, value)
    if @values.key?(name)
      @values[name] = value
    elsif @enclosing
      @enclosing.assign(name, value)
    else
      raise "Undefined variable '#{name}'."
    end
  end

  def get_at(distance, name)
    env = self
    distance.times { env = env.instance_variable_get(:@enclosing) }
    env.instance_variable_get(:@values)[name]
  end

  def assign_at(distance, name, value)
    env = self
    distance.times { env = env.instance_variable_get(:@enclosing) }
    env.instance_variable_get(:@values)[name] = value
  end
end
