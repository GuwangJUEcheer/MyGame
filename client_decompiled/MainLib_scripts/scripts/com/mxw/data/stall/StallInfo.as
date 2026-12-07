package com.mxw.data.stall
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class StallInfo implements ISerializable
   {
      
      public var playerLevel:int = 0;
      
      public var petnum:int = 0;
      
      public var stallName:String = null;
      
      public var playerName:String = null;
      
      public var payerId:int = 0;
      
      public var itemnum:int = 0;
      
      public var moneynum:int = 0;
      
      public function StallInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.stallName = param1.readUTF();
         this.payerId = param1.readInt();
         this.playerName = param1.readUTF();
         this.playerLevel = param1.readInt();
         this.itemnum = param1.readInt();
         this.petnum = param1.readInt();
         this.moneynum = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

