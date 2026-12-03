package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class StorageWindowEvent extends Event
   {
      
      public static const ITEM_MOVE:String = "StorageWindow_item_move";
      
      public static const ITEM_DROP:String = "storageItemDrop";
      
      public static const CLEAR_PACK:String = "storageClearPack";
      
      public static const ITEM_ACTIVE:String = "StorageWindow_item_active";
      
      public static const ITEM_SAVE:String = "StorageWindow_itemSave";
      
      public static const ITEM_PLY:String = "StorageWindow_itemPly";
      
      public static const MONEY_SAVE:String = "StorageWindow_moneysave";
      
      public static const MONEY_PLY:String = "StorageWindow_moneyply";
      
      public var money:Number;
      
      public var src:int;
      
      public var dst:int;
      
      public var category:int;
      
      public var count:int;
      
      public var data:Object;
      
      public var id:int;
      
      public function StorageWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

