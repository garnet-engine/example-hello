# Benchmark load for hello: N small sprites that move every frame, and a
# frame-time report (median, p90, p99, max of wall time between frames)
# printed when the world closes. Enabled by GARNET_HELLO_LOAD in main.cr.
class HelloLoad
  include Garnet::Prelude
  include Plugin

  struct LoadSprite < Garnet::Component
    getter index : Int32

    def initialize(@index : Int32)
    end
  end

  class Metrics
    getter times = [] of Float64
    property last : Time::Instant? = nil
  end

  def initialize(@count : Int32)
  end

  def build(world : World) : Nil
    world.resource(Metrics) { Metrics.new }
    count = @count

    world.schedule.add(:startup, name: "hello.load.spawn") do |w, _|
      random = Random.new(7)
      count.times do |index|
        w.spawn(
          LoadSprite.new(index + 1),
          Name.new("load-#{index}"),
          Transform.new,
          Sprite.new(
            TextureRegion.new(Drawing.white),
            width: 6_f32,
            height: 6_f32,
            tint: Color.new(random.rand.to_f32, random.rand.to_f32, 1_f32, 1_f32),
          ),
        )
      end
    end

    world.schedule.add(:update, name: "hello.load") do |w, _|
      metrics = w.resource(Metrics)
      now = Time.instant
      metrics.last.try { |last| metrics.times << (now - last).total_milliseconds }
      metrics.last = now
      screen = w.resource(Screen)
      phase = metrics.times.size * 0.02
      w.query(Garnet::Mut(Transform), LoadSprite) do |_, transform, sprite|
        index = sprite.index
        angle = phase + index * 0.37
        transform.set(
          x: screen.width / 2 + ::Math.cos(angle) * (index % 400),
          y: screen.height / 2 + ::Math.sin(angle) * (index % 220),
        )
      end
    end
  end

  def close(world : World) : Nil
    metrics = world.resource?(Metrics) || return
    return if metrics.times.size < 10
    sorted = metrics.times[5..].sort
    pick = ->(q : Float64) { sorted[((sorted.size - 1) * q).round.to_i].round(2) }
    puts "frames=#{sorted.size} median_ms=#{pick.call(0.5)} p90_ms=#{pick.call(0.9)} p99_ms=#{pick.call(0.99)} max_ms=#{sorted.last.round(2)}"
  end
end
