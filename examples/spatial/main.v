// Demonstrates spatial playback with three pulses each at left, centre and right.
module main

import antono2.audio.playback
import os
import time

const spatial_master_gain = f32(0.15)
const pulse_on_time = 150 * time.millisecond
const pulse_gap = 250 * time.millisecond
const position_pause = 800 * time.millisecond

fn main() {
	run() or {
		eprintln(err)
		exit(1)
	}
}

fn run() ! {
	if os.args.len != 2 {
		return error('Usage: spatial <short-mono-file.wav|file.ogg> (six seconds, 15% master gain)')
	}
	mut audio := playback.new_audio(playback.AudioConfig{ volume: spatial_master_gain })!
	defer { audio.shutdown() }
	audio.set_listener([f32(0), 0, 0]!, [f32(0), 0, -1]!, [f32(0), 1, 0]!)!
	audio.load('pulse', os.args[1], playback.SoundConfig{ min_distance: 5 })!
	info := audio.info('pulse')!
	if info.channels != 1 {
		return error('Use a mono file so the example demonstrates spatial positioning clearly')
	}
	for i, x in [f32(-4), 0, 4] {
		println(['Left', 'Centre', 'Right'][i])
		audio.set_sound_position('pulse', x, 0, -1)!
		for _ in 0 .. 3 {
			audio.play('pulse')!
			time.sleep(pulse_on_time)
			audio.stop('pulse')!
			time.sleep(pulse_gap)
		}
		time.sleep(position_pause)
	}
}
