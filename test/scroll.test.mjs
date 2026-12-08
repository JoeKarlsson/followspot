import assert from "node:assert/strict";
import { test } from "node:test";
import { scrollStep } from "../public/scroll.js";

test("eases part of the way toward the target each frame", () => {
  const next = scrollStep(0, 100, 1 / 60, false);
  assert.ok(next > 0 && next < 100);
});

test("jumps straight to the target when instant (load, key jumps, reduced motion)", () => {
  assert.equal(scrollStep(0, 100, 1 / 60, true), 100);
});

test("never overshoots on a long frame", () => {
  assert.equal(scrollStep(0, 100, 0.5, false), 100);
});
