extends RefCounted
# Validate the complete payload before replacing either generation.
static func read(path,world,version):
	if not FileAccess.file_exists(path): return {}
	var stream=FileAccess.open(path,FileAccess.READ)
	if not stream or stream.get_length()<40: return {}
	var digest=stream.get_buffer(32)
	var payload=stream.get_buffer(stream.get_length()-32)
	if checksum(payload)!=digest: return {}
	var data=bytes_to_var(payload)
	if not data is Dictionary or data.get("seed")!=world or data.get("version")!=version: return {}
	if not data.get("hero") is Vector3 or not data.hero.is_finite(): return {}
	if not data.get("crew") is Array or data.crew.size()!=5 or not data.get("builds") is Array: return {}
	return data

static func commit(path,data):
	var temp=path+".tmp"
	var stream=FileAccess.open(temp,FileAccess.WRITE)
	if not stream: return false
	var payload=var_to_bytes(data)
	stream.store_buffer(checksum(payload))
	stream.store_buffer(payload)
	stream.flush()
	stream.close()
	if not read(temp,data.seed,data.version): return false
	var dest=ProjectSettings.globalize_path(path)
	if read(path,data.seed,data.version):
		if DirAccess.rename_absolute(dest,dest+".bak")!=OK: return false
	return DirAccess.rename_absolute(dest+".tmp",dest)==OK

static func checksum(payload):
	var ctx=HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(payload)
	return ctx.finish()
