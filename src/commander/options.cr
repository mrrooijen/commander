class Commander::Options
  getter string, int, float, bool, null

  def initialize
    @string = Hash(String, String).new
    @int = Hash(String, Int32 | Int64).new
    @float = Hash(String, Float32 | Float64).new
    @bool = Hash(String, Bool).new
    @null = Hash(String, Nil).new
  end

  def set(key, value : String)
    string[key] = value
  end

  def set(key, value : Int32 | Int64)
    int[key] = value
  end

  def set(key, value : Float32 | Float64)
    float[key] = value
  end

  def set(key, value : Bool)
    bool[key] = value
  end

  def set(key, value : Nil)
    null[key] = value
  end

  def value(key : String) : Types
    return string[key] if string.has_key?(key)
    return int[key] if int.has_key?(key)
    return float[key] if float.has_key?(key)
    return bool[key] if bool.has_key?(key)
    return null[key] if null.has_key?(key)

    raise KeyError.new("Missing option: #{key}")
  end
end

struct Commander::OptionsView(T)
  def initialize(@data : T)
  end

  macro method_missing(call)
    {% if call.args.empty? && call.named_args.is_a?(Nop) && call.block.is_a?(Nop) %}
      @data[:{{call.name.id}}]
    {% else %}
      {% raise "undefined option `#{call.name}`" %}
    {% end %}
  end
end
