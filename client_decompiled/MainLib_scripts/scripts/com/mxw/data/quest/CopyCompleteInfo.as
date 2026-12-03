package com.mxw.data.quest
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CopyCompleteInfo implements ISerializable
   {
      
      public var copyId:int;
      
      public var completeCount:int;
      
      public var isUsed:Boolean;
      
      public function CopyCompleteInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.copyId = param1.readInt();
         this.completeCount = param1.readShort();
         this.isUsed = param1.readBoolean();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

