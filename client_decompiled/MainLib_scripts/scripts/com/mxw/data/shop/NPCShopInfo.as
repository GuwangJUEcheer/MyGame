package com.mxw.data.shop
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class NPCShopInfo implements ISerializable
   {
      
      public var npcId:int;
      
      public var tabs:NpcShopTabList = new NpcShopTabList();
      
      public function NPCShopInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.npcId = param1.readUnsignedInt();
         this.tabs.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

