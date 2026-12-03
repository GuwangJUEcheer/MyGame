package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class War3V3EndStatics implements ISerializable
   {
      
      public var arr:Array;
      
      public var blueFlagCnt:int;
      
      public var yellowFlagCnt:int;
      
      public var result:int;
      
      public function War3V3EndStatics()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc3_:PlayerEndStatics = null;
         this.yellowFlagCnt = param1.readInt();
         this.blueFlagCnt = param1.readInt();
         this.result = param1.readInt();
         this.arr = [];
         var _loc2_:int = 0;
         while(_loc2_ < 6)
         {
            _loc3_ = new PlayerEndStatics();
            _loc3_.decode(param1);
            this.arr.push(_loc3_);
            _loc2_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

