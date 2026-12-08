// How far the script scrolls toward the reading line each frame. Pure, so
// the easing and its reduced-motion switch are unit-tested.

// Time constant of the ease: the gap closes by about 63% every 1/6 s.
const RATE = 6;

// The next scroll offset. `instant` jumps straight to the target: on load,
// after a key jump, and always when the user asked for reduced motion.
export function scrollStep(current, target, dt, instant) {
  if (instant) return target;
  return current + (target - current) * Math.min(1, dt * RATE);
}
