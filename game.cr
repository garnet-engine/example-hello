# Required after "garnet-engine" (see main.cr and spec/hello_spec.cr).

# Pure ECS plugin: spawns a player sprite entity on startup and moves it each
# fixed step using the default `:move` action (WASD, arrow keys or left stick),
# or follows a finger on touch screens.
class Hello
  include Garnet::Prelude
  include Plugin

  SPEED = 240_f32 # logical units per second

  struct Player < Garnet::Component
    getter speed : Float32

    def initialize(@speed : Float32 = SPEED)
    end
  end

  def build(world : World) : Nil
    world.schedule.add(:startup, name: "hello.spawn") do |w, _|
      screen = w.resource(Screen)
      w.spawn(
        Player.new,
        Name.new("player"),
        Transform.new(x: screen.width / 2, y: screen.height / 2),
        Sprite.new(
          TextureRegion.new(Drawing.white),
          width: 48_f32,
          height: 48_f32,
          anchor_x: 0.5_f32,
          anchor_y: 0.5_f32,
          tint: Color.new(0.95_f32, 0.45_f32, 0.2_f32, 1_f32),
        ),
      )
    end

    world.schedule.add(:fixed_update, name: "hello.move") do |w, seconds|
      x, y = w.resource(Actions).vector(:move)
      w.query(Garnet::Mut(Transform), Player) do |_, transform, player|
        transform.x += x * player.speed * seconds
        transform.y += y * player.speed * seconds
      end
    end

    # On touch screens the player follows the first finger down.
    world.schedule.add(:update, name: "hello.touch") do |w, _|
      touch = nil
      w.resource(Devices).touches.each { |contact| touch ||= contact }
      next unless finger = touch
      w.query(Garnet::Mut(Transform), Player) do |_, transform, _|
        transform.set(x: finger.x, y: finger.y)
      end
    end
  end
end
