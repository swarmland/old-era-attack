extends RefCounted

# Local eye midpoint, half the pupil separation, and the forward depth
# of the sockets in the packed Meshy rest pose. +Z faces the camera.
const EYES={
 "king":Vector4(-.0009,1.922,.0315,.141),
 "king_elf":Vector4(0.,1.8896,.0341,.130),
 "king_dwarf":Vector4(0.,1.901,.0464,.165),
 "archon":Vector4(-.0004,1.873,.0311,.131),
 "wizard":Vector4(.0035,1.9561,.0298,.122),
 "geomancer":Vector4(-.0004,1.8371,.0468,.090),
 "stormbinder":Vector4(.0009,1.9579,.0298,.113),
 "reaver":Vector4(0.,1.8896,.035,.111),
 "sun_knight":Vector4(.0004,1.7943,.0328,.116),
 "stonewarden":Vector4(-.0009,1.8914,.056,.191),
 "shooter":Vector4(.0004,1.9063,.0337,.142),
 "shooter_elf":Vector4(.0088,1.8756,.035,.134),
 "shooter_dwarf":Vector4(0.,1.9001,.0438,.115)
}

# Iris, secondary textile and metal tint. The sash retains the team dye.
const LIVERY={
 "king":["586d78","762638","f8daa3"],
 "king_elf":["80a9ae","699895","d5eef2"],
 "king_dwarf":["805237","333861","ffbf79"],
 "archon":["9277ad","574073","ffe5b3"],
 "wizard":["779a88","496034","dbb974"],
 "geomancer":["c38a41","9c5329","e5a674"],
 "stormbinder":["37dfff","423773","c8d7ff"],
 "vanguard":["000000","942033","c3d6e5"],
 "reaver":["e6ac49","784336","ca9b72"],
 "sun_knight":["76895b","984b27","ffce79"],
 "stonewarden":["81938a","314543","a9c3c8"],
 "shooter":["738994","3d4a64","c1d3db"],
 "shooter_elf":["809f9b","31684e","f2d08c"],
 "shooter_dwarf":["936538","82432e","e79756"]
}

static func dress(material,model):
 material.set_shader_parameter("hero",LIVERY.has(model))
 if not LIVERY.has(model): return
 var palette=LIVERY[model]
 material.set_shader_parameter("iris",Color(palette[0]))
 material.set_shader_parameter("cloth",Color(palette[1]))
 material.set_shader_parameter("alloy",Color(palette[2]))
 material.set_shader_parameter("portrait",EYES.has(model))
 material.set_shader_parameter("weathered",model in ["wizard","king","shooter_dwarf","geomancer","stonewarden"])
 material.set_shader_parameter("orc",model in ["stormbinder","reaver"])
 material.set_shader_parameter("freckles",model in ["sun_knight","shooter_elf","king_dwarf"])
