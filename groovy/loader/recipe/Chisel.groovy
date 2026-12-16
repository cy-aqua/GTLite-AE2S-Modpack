import team.chisel.api.carving.CarvingUtils

import static gregtech.api.GTValues.*

import static util.GroovyUtil.*

log.info("Starting to load Chisel Recipes...")

/* -------------------------------------------------------------------------- */
def assembler = recipemap('assembler')
/* -------------------------------------------------------------------------- */
def redstone_torch_group = 'redstone_torch'
def wooden_pressure_plate_group = 'wooden_pressure_plate'
def stone_pressure_plate_group = 'stone_pressure_plate'
def heavy_weighted_pressure_plate_group = 'heavy_weighted_pressure_plate'
def light_weighted_pressure_plate_group = 'light_weighted_pressure_plate'
def dark_steel_pressure_plate_group = 'dark_steel_pressure_plate'
def block_detector_group = 'block_detector'
def p2p_tunnels_group = 'p2p_tunnels'
def certus_group = 'certus'
/* -------------------------------------------------------------------------- */

// Redstone Torch Group
crafting.removeByOutput(item('ae2:light_detector'), false)
mods.chisel.carving.addGroup(redstone_torch_group)
mods.chisel.carving.addVariation(redstone_torch_group, item('minecraft:redstone_torch'))
mods.chisel.carving.addVariation(redstone_torch_group, item('ae2:quartz_fixture'))
mods.chisel.carving.addVariation(redstone_torch_group, item('ae2:light_detector'))

// Wooden Pressure Plate
mods.chisel.carving.addGroup(wooden_pressure_plate_group)
mods.chisel.carving.addVariation(wooden_pressure_plate_group, item('minecraft:wooden_pressure_plate'))
mods.chisel.carving.addVariation(wooden_pressure_plate_group, item('enderio:block_painted_pressure_plate', 1))

// Stone Pressure Plate
mods.chisel.carving.addGroup(stone_pressure_plate_group)
mods.chisel.carving.addVariation(stone_pressure_plate_group, item('minecraft:stone_pressure_plate'))
mods.chisel.carving.addVariation(stone_pressure_plate_group, item('enderio:block_painted_pressure_plate', 3))

// Heavy Weighted Pressure Plate
mods.chisel.carving.addGroup(heavy_weighted_pressure_plate_group)
mods.chisel.carving.addVariation(heavy_weighted_pressure_plate_group, item('minecraft:heavy_weighted_pressure_plate'))
mods.chisel.carving.addVariation(heavy_weighted_pressure_plate_group, item('enderio:block_painted_pressure_plate', 5))

// Light Weighted Pressure Plate
mods.chisel.carving.addGroup(light_weighted_pressure_plate_group)
mods.chisel.carving.addVariation(light_weighted_pressure_plate_group, item('minecraft:light_weighted_pressure_plate'))
mods.chisel.carving.addVariation(light_weighted_pressure_plate_group, item('enderio:block_painted_pressure_plate', 7))

// Dark Steel Pressure Plate
crafting.shapedBuilder()
    .name(resource('gtlite:dark_steel_pressure_plate'))
    .shape('   ',
           'II ',
           '   ')
    .key('I', ore('ingotSteel'))
    .output(item('enderio:block_painted_pressure_plate', 8))
    .register()

assembler.recipeBuilder()
    .circuitMeta(2)
    .inputs(ore('ingotSteel') * 2)
    .outputs(item('enderio:block_painted_pressure_plate', 8))
    .EUt(4) // ULV
    .duration(5 * SECOND)
    .buildAndRegister()

mods.chisel.carving.addGroup(dark_steel_pressure_plate_group)
mods.chisel.carving.addVariation(dark_steel_pressure_plate_group, item('enderio:block_painted_pressure_plate', 8))
mods.chisel.carving.addVariation(dark_steel_pressure_plate_group, item('enderio:block_painted_pressure_plate', 9))

// Block Detector
crafting.shapedBuilder()
    .name(resource('gtlite:block_detector'))
    .shape('PSP',
           'GRG',
           'PPP')
    .key('R', item('projectred-core:resource_item', 2)) // Wire Board
    .key('S', metaitem('sensor.lv'))
    .key('P', ore('plateSteel'))
    .key('G', item('minecraft:glass'))
    .output(item('enderio:block_detector_block'))
    .register()

mods.chisel.carving.addGroup(block_detector_group)
mods.chisel.carving.addVariation(block_detector_group, item('enderio:block_detector_block'))
mods.chisel.carving.addVariation(block_detector_group, item('enderio:block_detector_block_silent'))

// P2P Tunnels
mods.chisel.carving.addGroup(p2p_tunnels_group)
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:me_p2p_tunnel')) // ME
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:redstone_p2p_tunnel')) // Redstone
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:item_p2p_tunnel')) // Item
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:fluid_p2p_tunnel')) // Fluid
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:light_p2p_tunnel')) // Light
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:fe_p2p_tunnel')) // FE
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:gteu_p2p_tunnel')) // GTEU
mods.chisel.carving.addVariation(p2p_tunnels_group, item('ae2:pattern_provider_p2p_tunnel')) // Pattern Provider

// AE2 Certus Quartz Block Group (clean bogus minecraft:air from Chisel's legacy appliedenergistics2:* lookup, then register AE2S blocks into built-in 'certus' group)
def chiselRegistry = CarvingUtils.getChiselRegistry()
def certusGroup = chiselRegistry?.getGroup(certus_group)
if (certusGroup != null) {
    chiselRegistry.removeGroup(certus_group)
    certusGroup.removeVariation(CarvingUtils.variationFor(blockstate('minecraft:air'), 0))
    chiselRegistry.addGroup(certusGroup)
} else {
    mods.chisel.carving.addGroup(certus_group)
}
mods.chisel.carving.addVariation(certus_group, item('ae2:quartz_block'))
mods.chisel.carving.addVariation(certus_group, item('ae2:quartz_pillar'))
mods.chisel.carving.addVariation(certus_group, item('ae2:chiseled_quartz_block'))
mods.chisel.carving.addVariation(certus_group, item('ae2:cut_quartz_block'))
mods.chisel.carving.addVariation(certus_group, item('ae2:quartz_bricks'))
mods.chisel.carving.addVariation(certus_group, item('ae2:smooth_quartz_block'))