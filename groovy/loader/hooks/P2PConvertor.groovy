package loader.hooks

import net.minecraft.item.ItemStack
import org.apache.commons.lang3.tuple.Pair

class P2PConvertor 
{

    private static ItemStack p2pStack = null
    private static List<Pair<String, ItemStack>> p2pVariants = null
    
    public static ItemStack getP2PStack() 
    {
        if (p2pStack != null) return p2pStack
        p2pStack = item('ae2:me_p2p_tunnel')
        return p2pStack
    }

    public static List<Pair<String, ItemStack>> getP2PVariants()
    {
        if (p2pVariants != null) return p2pVariants
        p2pVariants = [
            Pair.of('Redstone', item('ae2:redstone_p2p_tunnel')),
            Pair.of('Item', item('ae2:item_p2p_tunnel')),
            Pair.of('Fluid', item('ae2:fluid_p2p_tunnel')),
            Pair.of('Light', item('ae2:light_p2p_tunnel')),
            Pair.of('RF', item('ae2:fe_p2p_tunnel')),
            Pair.of('GTEU', item('ae2:gteu_p2p_tunnel')),
            Pair.of('PatternProvider', item('ae2:pattern_provider_p2p_tunnel'))
        ]
        return p2pVariants
    }

}