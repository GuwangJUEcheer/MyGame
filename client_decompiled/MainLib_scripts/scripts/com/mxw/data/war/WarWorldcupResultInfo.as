package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class WarWorldcupResultInfo implements ISerializable
   {
      
      public var nextWarTime:int;
      
      public var name:String;
      
      public var rank:int;
      
      public var charId:int;
      
      public var zhuWeiCnt:int;
      
      public var xiaoZu:int;
      
      public function WarWorldcupResultInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

