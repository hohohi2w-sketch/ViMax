#!/usr/bin/env python3
"""Packs the Luau sources in src/ into a Roblox place file (ShootForPets.rbxlx).

Usage:  python3 build_place.py
Then open ShootForPets.rbxlx in Roblox Studio and press Play.

Naming follows Rojo conventions:
  *.server.lua -> Script, *.client.lua -> LocalScript, *.lua -> ModuleScript, folder -> Folder
"""
import itertools
import os
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "ShootForPets.rbxlx")

_ref = itertools.count(1)


def ref():
    return "RBX%08X" % next(_ref)


def cdata(text):
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def script_item(path, indent):
    name = os.path.basename(path)
    if name.endswith(".server.lua"):
        cls, inst = "Script", name[: -len(".server.lua")]
    elif name.endswith(".client.lua"):
        cls, inst = "LocalScript", name[: -len(".client.lua")]
    else:
        cls, inst = "ModuleScript", name[: -len(".lua")]
    with open(path, encoding="utf-8") as f:
        source = f.read()
    pad = " " * indent
    return (
        f'{pad}<Item class="{cls}" referent="{ref()}">\n'
        f"{pad}  <Properties>\n"
        f'{pad}    <string name="Name">{escape(inst)}</string>\n'
        f'{pad}    <ProtectedString name="Source">{cdata(source)}</ProtectedString>\n'
        f"{pad}  </Properties>\n"
        f"{pad}</Item>\n"
    )


def children_of(directory, indent):
    out = ""
    for entry in sorted(os.listdir(directory)):
        full = os.path.join(directory, entry)
        if os.path.isdir(full):
            pad = " " * indent
            out += (
                f'{pad}<Item class="Folder" referent="{ref()}">\n'
                f'{pad}  <Properties><string name="Name">{escape(entry)}</string></Properties>\n'
                + children_of(full, indent + 2)
                + f"{pad}</Item>\n"
            )
        elif entry.endswith(".lua"):
            out += script_item(full, indent)
    return out


def service(cls, props="", body=""):
    return (
        f'  <Item class="{cls}" referent="{ref()}">\n'
        f"    <Properties>\n"
        f'      <string name="Name">{cls}</string>\n'
        f"{props}"
        f"    </Properties>\n"
        f"{body}"
        f"  </Item>\n"
    )



def hint_part():
    """Sichtbares Schild im Bearbeitungsmodus (wird beim Spielstart entfernt)."""
    sign_text = "SHOOT FOR PETS\nDruecke oben auf PLAY, um die Welt zu bauen!"
    return (
        f'    <Item class="Part" referent="{ref()}">\n'
        "      <Properties>\n"
        '        <string name="Name">EditModeHint</string>\n'
        '        <bool name="Anchored">true</bool>\n'
        '        <CoordinateFrame name="CFrame"><X>0</X><Y>12</Y><Z>230</Z>'
        "<R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>\n"
        '        <Vector3 name="size"><X>40</X><Y>16</Y><Z>1</Z></Vector3>\n'
        '        <Color3uint8 name="Color3uint8">4280887116</Color3uint8>\n'
        "      </Properties>\n"
        f'      <Item class="SurfaceGui" referent="{ref()}">\n'
        '        <Properties><string name="Name">Sign</string><token name="Face">2</token></Properties>\n'
        f'        <Item class="TextLabel" referent="{ref()}">\n'
        "          <Properties>\n"
        f'            <string name="Text">{sign_text}</string>\n'
        '            <bool name="TextScaled">true</bool>\n'
        '            <UDim2 name="Size"><XS>1</XS><XO>0</XO><YS>1</YS><YO>0</YO></UDim2>\n'
        '            <Color3 name="TextColor3"><R>1</R><G>0.85</G><B>0.3</B></Color3>\n'
        '            <float name="BackgroundTransparency">1</float>\n'
        "          </Properties>\n"
        "        </Item>\n"
        "      </Item>\n"
        "    </Item>\n"
        f'    <Item class="Part" referent="{ref()}">\n'
        "      <Properties>\n"
        '        <string name="Name">EditModeHintFloor</string>\n'
        '        <bool name="Anchored">true</bool>\n'
        '        <CoordinateFrame name="CFrame"><X>0</X><Y>-1</Y><Z>245</Z>'
        "<R00>1</R00><R01>0</R01><R02>0</R02><R10>0</R10><R11>1</R11><R12>0</R12><R20>0</R20><R21>0</R21><R22>1</R22></CoordinateFrame>\n"
        '        <Vector3 name="size"><X>60</X><Y>2</Y><Z>60</Z></Vector3>\n'
        '        <Color3uint8 name="Color3uint8">4284262485</Color3uint8>\n'
        "      </Properties>\n"
        "    </Item>\n"
    )

def build():
    workspace_props = (
        '      <bool name="StreamingEnabled">false</bool>\n'
        '      <bool name="FilteringEnabled">true</bool>\n'
    )
    # Technology 4 = Future (bestes Licht mit Schatten von Lampen)
    lighting_props = (
        '      <token name="Technology">4</token>\n'
        '      <bool name="GlobalShadows">true</bool>\n'
        '      <float name="Brightness">3.2</float>\n'
        '      <float name="EnvironmentDiffuseScale">1</float>\n'
        '      <float name="EnvironmentSpecularScale">1</float>\n'
        '      <string name="TimeOfDay">14:30:00</string>\n'
    )
    starter_player = (
        f'  <Item class="StarterPlayer" referent="{ref()}">\n'
        "    <Properties>\n"
        '      <string name="Name">StarterPlayer</string>\n'
        '      <float name="CameraMaxZoomDistance">200</float>\n'
        "    </Properties>\n"
        f'    <Item class="StarterPlayerScripts" referent="{ref()}">\n'
        '      <Properties><string name="Name">StarterPlayerScripts</string></Properties>\n'
        + children_of(os.path.join(SRC, "StarterPlayerScripts"), 6)
        + "    </Item>\n"
        "  </Item>\n"
    )
    xml = (
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
        + service("Workspace", workspace_props, hint_part())
        + service("Lighting", lighting_props)
        + service("ReplicatedStorage", body=children_of(os.path.join(SRC, "ReplicatedStorage"), 4))
        + service("ServerScriptService", body=children_of(os.path.join(SRC, "ServerScriptService"), 4))
        + starter_player
        + "</roblox>\n"
    )
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(xml)
    print("Wrote", OUT)


if __name__ == "__main__":
    build()
