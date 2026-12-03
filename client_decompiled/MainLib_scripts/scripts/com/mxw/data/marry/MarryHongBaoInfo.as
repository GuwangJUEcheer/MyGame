package com.mxw.data.marry
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class MarryHongBaoInfo implements ISerializable
   {
      
      public var money:int = 0;
      
      public var level:int = 0;
      
      public var binKeName:String = null;
      
      public function MarryHongBaoInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.binKeName = param1.readUTF();
         this.level = param1.readInt();
         this.money = param1.readInt();
      }
   }
}

