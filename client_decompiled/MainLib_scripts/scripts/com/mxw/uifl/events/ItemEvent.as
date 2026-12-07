package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class ItemEvent extends Event
   {
      
      public static const ITEM_DRAG:String = "itemDrag";
      
      public static const ITEM_DROP:String = "itemDrop";
      
      public static const UNEQUIP:String = "unequip";
      
      public static const EQUIP:String = "equip";
      
      public static const USE:String = "use";
      
      public static const CHAR_WINDOW_USE:String = "charWindowUse";
      
      public static const DOUBLE_UNEQUIP:String = "doubleUnequip";
      
      public static const RECHARGE:String = "recharge";
      
      public static const PET_EQUIP:String = "petEquip";
      
      public static const PET_DOUBLE_UNEQUIP:String = "petDoubleUnequip";
      
      public static const ITEM_ACTIVE:String = "itemActive";
      
      public static const ITEM_SPLIT:String = "itemSplit";
      
      public static const ITEM_DESTROY:String = "itemDestroy";
      
      public static const CLEAR_PACK:String = "itemClearPack";
      
      public static const USE_FUDAI:String = "useFudai";
      
      public var dst:int;
      
      public var category:int;
      
      public var splitCount:int;
      
      public var useAll:Boolean;
      
      public var id:int;
      
      public var reelId:int;
      
      public var curComponent:*;
      
      public var dropCount:int;
      
      public var src:int;
      
      public var position:int;
      
      public var data:Object;
      
      public var eqnewslot:int;
      
      public var petIndex:int;
      
      public var proxyData:Object;
      
      public var coinCount:int;
      
      public function ItemEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

