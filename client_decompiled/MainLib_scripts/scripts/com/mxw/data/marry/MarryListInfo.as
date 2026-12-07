package com.mxw.data.marry
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class MarryListInfo implements ISerializable
   {
      
      public var channel:int = -1;
      
      public var mPlayerId:int = -1;
      
      public var time:Number = 0;
      
      public var nPlayerId:int = -1;
      
      public var mName:String = "";
      
      public var nName:String = "";
      
      public var type:int = 0;
      
      public var stats:int = 0;
      
      public function MarryListInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.type = param1.readInt();
         this.time = param1.readDouble();
         this.stats = param1.readInt();
         this.mName = param1.readUTF();
         this.nName = param1.readUTF();
         this.channel = param1.readInt();
         this.mPlayerId = param1.readInt();
         this.nPlayerId = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

