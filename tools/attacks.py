"""Three four-pose attacks per spirit. Numbers are in fauna's local drawing space.

Each row of four samples follows the same order: wind-up, contact, follow-through,
return. The full body leads the gesture; secondary joints may continue past it.
"""
from dataclasses import dataclass
from paint import at, g


@dataclass(frozen=True)
class Attack:
    step: int  # 0..2
    phase: int  # 0..3

    def sample(self, first, second, third):
        return (first, second, third)[self.step][self.phase]

    def body(self, key, drawing):
        # A flying or swimming creature can bank around its centre. Grounded
        # characters pivot on the planted foot, trading heel lift for reach.
        style = STYLES[key]
        x, y, tilt = BODIES[style][self.step][self.phase]
        # Keep the widest tips (horns, antennae and claws) inside their cells.
        offsets = OFFSETS.get((key, self.step))
        if offsets:
            x += offsets[self.phase]
        if key=='mantis' and self.step==2:
            y += [0,3,11,0][self.phase]
        if style in ('wing', 'fan', 'pour'):
            return at(x,y,rotate(drawing,150,124,tilt))
        if key == 'emberhog' and self.step == 2:
            return at(x,[-3,-15,-18,-11][self.phase],rotate(drawing,145,130,[-12,75,179,332][self.phase]))
        if key == 'lotus' and self.step == 2:
            y -= [0,21,13,0][self.phase]
        if key == 'reed' and self.step == 2:
            tilt = [-3,-10,-7,2][self.phase]
        pivot = 198 if tilt > 0 else 89
        return at(x,y,rotate(drawing,pivot,225,tilt))


def rotate(drawing,x,y,angle):
    return g(f'rotate({angle} {x} {y})',drawing)


OFFSETS = {
    ('thunderclaw',0):(8,0,0,0), ('thunderclaw',1):(8,0,0,0), ('thunderclaw',2):(8,0,0,0),
    ('warden',1):(8,0,0,0), ('kite',0):(0,-8,0,0), ('kite',2):(0,-8,0,0),
    ('koi',2):(6,0,0,0), ('sail',1):(0,0,-5,0), ('tilehorn',1):(0,-15,-9,0),
    ('lotus',2):(5,0,0,0), ('sand',2):(0,-15,0,0),
}

STYLES = {
    'otter':'staff', 'whale':'pour', 'gecko':'roll', 'owl':'wing', 'ram':'ram',
    'bee':'fan', 'scorpion':'cut', 'horse':'ram', 'sealion':'root', 'dragon':'pour',
    'maple':'wing','tapir':'ram','badger':'cut','swift':'fan','snail':'root',
    'capbear':'heavy','stoat':'roll','moth':'wing','eel':'pour','mammoth':'heavy',
    'bud':'staff','frost':'staff','warden':'heavy','thunderclaw':'heavy',
    'mantis':'cut','tilehorn':'ram','bell':'ram','emberhog':'roll','sail':'roll',
    'dusk':'wing','volt':'wing','crane':'wing','kite':'wing','fanbird':'fan',
    'bloom':'root','koi':'pour','lotus':'root','sand':'root','reed':'root',
}

# Local foot or centre travel (x, y, clockwise degrees). No change to collisions.
BODIES = {
    'staff': (
        [(-5,0,-4),(9,0,6),(8,0,8),(3,0,2)],
        [(-7,0,-3),(15,0,4),(11,0,3),(4,0,0)],
        [(-8,0,4),(11,-5,-4),(9,-13,-6),(5,-2,-2)]),
    'heavy': (
        [(-7,0,-4),(10,0,5),(8,0,4),(2,0,1)],
        [(-4,-5,-6),(6,0,7),(4,0,6),(1,0,2)],
        [(-7,0,3),(9,-4,-4),(7,-8,-6),(3,0,-2)]),
    'cut': (
        [(-6,0,-5),(6,0,6),(7,0,5),(2,0,1)],
        [(-7,0,4),(8,-3,-5),(6,-5,-4),(0,0,0)],
        [(-8,0,3),(14,-6,-3),(10,-13,-6),(4,-3,-1)]),
    'ram': (
        [(-8,0,-2),(8,0,3),(4,0,2),(0,0,0)],
        [(-9,0,-3),(13,0,5),(14,0,3),(6,0,1)],
        [(-12,0,2),(16,0,-3),(13,0,-6),(5,0,-2)]),
    'roll': (
        [(-6,0,-3),(10,0,2),(6,0,3),(0,0,0)],
        [(-6,0,3),(12,0,0),(17,0,-1),(5,0,0)],
        [(-6,0,2),(12,-9,-5),(10,-17,-8),(4,-4,-3)]),
    'wing': (
        [(-8,2,-4),(11,-5,5),(6,3,7),(0,2,2)],
        [(-5,8,6),(3,-8,-7),(8,-4,-4),(1,4,2)],
        [(-8,-10,-6),(12,1,7),(10,13,10),(2,6,3)]),
    'fan': (
        [(-5,3,-5),(9,-3,4),(6,3,6),(0,1,1)],
        [(-6,-6,6),(6,5,-8),(6,3,-6),(1,0,1)],
        [(-9,9,-6),(11,-7,1),(7,-12,3),(1,-3,2)]),
    'pour': (
        [(-4,1,-6),(8,2,7),(6,5,10),(0,1,3)],
        [(-8,7,10),(7,-6,-9),(3,-5,-5),(0,2,1)],
        [(-9,6,-7),(13,-4,3),(6,-10,7),(1,-2,2)]),
    'root': (
        [(-4,0,-3),(5,0,3),(4,0,5),(0,0,1)],
        [(-5,0,2),(9,0,-4),(7,0,-5),(2,0,-1)],
        [(-7,0,-3),(10,0,4),(5,0,2),(0,0,0)]),
}
