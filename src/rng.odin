package main

RNG_DEFAULT_SEED :: u32(2463534242)

Rng :: struct {
	state: u32,
}

rng_init :: proc(seed: u32) -> Rng {
	if seed == 0 {
		return Rng{state = RNG_DEFAULT_SEED}
	}

	return Rng{state = seed}
}

rng_next :: proc(rng: ^Rng) -> u32 {
	x := rng.state

	if x == 0 {
		x = RNG_DEFAULT_SEED
	}

	x ~= x << 13
	x ~= x >> 17
	x ~= x << 5

	rng.state = x

	return x
}

rng_range :: proc(rng: ^Rng, min_value: int, max_value: int) -> int {
	assert(min_value <= max_value)

	span := u64(max_value - min_value) + 1

	return min_value + int(u64(rng_next(rng)) % span)
}
