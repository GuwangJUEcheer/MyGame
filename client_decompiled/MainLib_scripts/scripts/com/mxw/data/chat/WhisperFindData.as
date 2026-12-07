package com.mxw.data.chat
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class WhisperFindData implements ISerializable
   {
      
      public static const RESULT_TYPE_FAILED:int = 0;
      
      public static const RESULT_TYPE_MAP:int = 1;
      
      public static const RESULT_TYPE_CHANNEL:int = 2;
      
      public static const RESULT_TYPE_CASH_SHOP:int = 3;
      
      public var resultValue:int;
      
      public var resultType:int;
      
      public var targetPlayerName:String;
      
      public function WhisperFindData()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.targetPlayerName = _loc2_.value;
         this.resultType = param1.readUnsignedByte();
         this.resultValue = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

