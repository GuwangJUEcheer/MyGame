package com.mxw.data
{
   import com.mxw.data.item.RingInfoList;
   import flash.utils.ByteArray;
   
   public class CharLookUpdateInfo implements ISerializable
   {
      
      public var charId:int;
      
      public var charLook:CharacterLook;
      
      public var ringInfos:RingInfoList;
      
      public var itemEffect:int = 0;
      
      public function CharLookUpdateInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.charLook = new CharacterLook();
         this.charLook.decode(param1);
         this.itemEffect = param1.readInt();
         this.ringInfos = new RingInfoList();
         this.ringInfos.decode(param1);
      }
   }
}

