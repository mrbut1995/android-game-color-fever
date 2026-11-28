extends Node
## Phát nhạc nền và SFX qua bus "Music" / "SFX". Các AudioStreamPlayer nằm trong audio_manager.tscn.
##
## Scene contract
## Exports:  (none)
## Emits:    (none)
## Handlers wired in scene: (none)
## Subscribes in code (EventBus/Model): (none)

@onready var _music: AudioStreamPlayer = %MusicPlayer
@onready var _sfx_players: Node = %SfxPlayers

func play_music(stream: AudioStream, restart: bool = false) -> void:
	if _music.stream == stream and _music.playing and not restart:
		return
	_music.stream = stream
	_music.play()

func stop_music() -> void:
	_music.stop()

func play_sfx(stream: AudioStream) -> void:
	for child in _sfx_players.get_children():
		var player := child as AudioStreamPlayer
		if player != null and not player.playing:
			player.stream = stream
			player.play()
			return
