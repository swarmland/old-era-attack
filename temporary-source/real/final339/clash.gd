extends RefCounted

# Fourth field of a replicated effect. Positive radii describe
# area effects, zero is a trace, negative one is a weapon contact.
const CONTACT=-1.
# Align the weapon, the defender and the first glint with the transient
# in the clash samples. The simulation applies the damage immediately.
const BEAT=.078
