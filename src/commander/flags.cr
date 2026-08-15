class Commander::Flags
  include Enumerable(Flag)

  getter flags : Array(Flag)

  def initialize(@flags = Array(Flag).new)
  end

  def each(&)
    flags.each { |flag| yield flag }
  end

  def add(name : Symbol, *, short : String = "", long : String? = nil, default : Types, description : String, persistent : Bool = false)
    long_flag = long.nil? ? "--#{name.to_s.gsub('_', '-')}" : long
    register(Flag.new do |flag|
      flag.name = name.to_s
      flag.short = short
      flag.long = long_flag
      flag.default = default
      flag.description = description
      flag.persistent = persistent
    end)
  end

  protected def find_long(value : String)
    each { |flag| return flag if flag.long == value }
    nil
  end

  protected def find_short(value : String)
    each { |flag| return flag if flag.short == value }
    nil
  end

  private def register(flag : Flag)
    flag.validate!
    flags << flag
  end
end
