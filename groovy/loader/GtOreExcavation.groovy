import gregtech.common.blocks.BlockOre
import net.minecraft.item.ItemStack
import net.minecraftforge.fml.common.registry.ForgeRegistries
import net.minecraftforge.oredict.OreDictionary

// postInit: match every host stone (including GTLite additions) by metadata wildcard.
// Register once per item even when scripts are reloaded.
def known = OreDictionary.getOres('oreGtAll').collect { it.item } as Set
int added = 0
ForgeRegistries.BLOCKS.each { block ->
    if (block instanceof BlockOre) {
        def stack = new ItemStack(block, 1, OreDictionary.WILDCARD_VALUE)
        if (known.add(stack.item)) {
            OreDictionary.registerOre('oreGtAll', stack)
            added++
        }
    }
}
log.info("oreGtAll: added $added BlockOre items, total ${known.size()}")
