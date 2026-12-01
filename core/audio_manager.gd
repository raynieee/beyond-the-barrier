extends Node

var music_player: AudioStreamPlayer
var default_track: AudioStream = preload("res://assets/charting-hvegel-main-version-44412-01-19.mp3")

func _ready() -> void:
	# Ensure the music manager keeps running even when the game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	# Restart the track whenever it ends, in case the audio file isn't imported with looping on
	music_player.finished.connect(music_player.play)
	
	# Play the background theme track in a loop
	play_music(default_track, -18.0)

func play_music(stream: AudioStream, volume_db: float = -18.0) -> void:
	if music_player.stream == stream and music_player.playing:
		return
		
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.play()

func stop_music() -> void:
	music_player.stop()
