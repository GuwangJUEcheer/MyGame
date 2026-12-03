package com.mxw.data
{
   import com.mxw.data.item.ItemList;
   import flash.utils.ByteArray;
   
   public class CharacterSimpleInfo implements ISerializable
   {
      
      public var equippedItems:ItemList = new ItemList();
      
      public var chongBai:int;
      
      public var shenqiItems:ItemList = new ItemList();
      
      public var biShi:int;
      
      public var ringItems:ItemList = new ItemList();
      
      public var lingQiItems:ItemList = new ItemList();
      
      public var renJuItems:ItemList = new ItemList();
      
      public var petId:int;
      
      public var face:int;
      
      public var cid:int;
      
      public function CharacterSimpleInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.cid = param1.readInt();
         if(this.cid < 0)
         {
            return;
         }
         this.face = param1.readInt();
         this.chongBai = param1.readInt();
         this.biShi = param1.readInt();
         this.equippedItems.decode(param1);
         this.shenqiItems.decode(param1);
         this.ringItems.decode(param1);
         this.petId = param1.readInt();
         this.lingQiItems.decode(param1);
         this.renJuItems.decode(param1);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

