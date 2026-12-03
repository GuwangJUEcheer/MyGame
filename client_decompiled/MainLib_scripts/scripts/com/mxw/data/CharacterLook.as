package com.mxw.data
{
   import com.mxw.data.item.EquippedInfoList;
   import flash.utils.ByteArray;
   
   public class CharacterLook implements ISerializable
   {
      
      public var gender:int;
      
      public var skinColor:int;
      
      public var maskedEquipments:EquippedInfoList = new EquippedInfoList();
      
      public var myEquipments:EquippedInfoList = new EquippedInfoList();
      
      public var lingEquip:int;
      
      public var lingQiColor:int;
      
      public var maiListId:int;
      
      public var maiExplodedCount:int;
      
      public var face:int;
      
      public function CharacterLook()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.gender = param1.readUnsignedByte();
         this.skinColor = param1.readUnsignedByte();
         this.face = param1.readInt();
         this.maiListId = param1.readUnsignedByte();
         this.maiExplodedCount = param1.readInt();
         this.myEquipments.decode(param1);
         this.maskedEquipments.decode(param1);
         this.lingEquip = param1.readInt();
         this.lingQiColor = param1.readInt();
      }
   }
}

