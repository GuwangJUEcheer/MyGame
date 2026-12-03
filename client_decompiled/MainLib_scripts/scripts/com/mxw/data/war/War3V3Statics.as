package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class War3V3Statics implements ISerializable
   {
      
      public var arr:Array;
      
      public var blueFlagCnt:int;
      
      public var yellowFlagCnt:int;
      
      public function War3V3Statics()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc3_:PlayerStatics = null;
         this.yellowFlagCnt = param1.readInt();
         this.blueFlagCnt = param1.readInt();
         this.arr = [];
         var _loc2_:int = 0;
         while(_loc2_ < 6)
         {
            _loc3_ = new PlayerStatics();
            _loc3_.decode(param1);
            this.arr.push(_loc3_);
            _loc2_++;
         }
      }
   }
}

