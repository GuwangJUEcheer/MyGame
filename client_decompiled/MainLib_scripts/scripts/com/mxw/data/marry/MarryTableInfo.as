package com.mxw.data.marry
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class MarryTableInfo implements ISerializable
   {
      
      public var wave:int = 0;
      
      public var channel:int = 0;
      
      public var mPlayer_name:String = "";
      
      public var mPlayer_id:int = 0;
      
      public var maxEatNum:int = -1;
      
      public var marryTable_cnt:int = -1;
      
      public var marry_type:int = -1;
      
      public var nPlayer_name:String = "";
      
      public var exp:int = 0;
      
      public var map_id:int = 0;
      
      public var nPlayer_id:int = 0;
      
      public var marryTable_id:int = 0;
      
      public var zq:int = 0;
      
      public var x:int = 0;
      
      public var y:int = 0;
      
      public function MarryTableInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.channel = param1.readInt();
         this.map_id = param1.readInt();
         this.mPlayer_id = param1.readInt();
         this.nPlayer_id = param1.readInt();
         this.mPlayer_name = param1.readUTF();
         this.nPlayer_name = param1.readUTF();
         this.marry_type = param1.readInt();
         this.wave = param1.readInt();
         var _loc2_:int = param1.readInt();
         this.marryTable_id = _loc2_ - 10000;
         this.exp = param1.readInt();
         this.zq = param1.readInt();
      }
   }
}

