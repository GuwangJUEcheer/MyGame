package com.mxw.data.copy
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CopyVisitInfo implements ISerializable
   {
      
      public var copyId:int = 0;
      
      public var count:int = 0;
      
      public function CopyVisitInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.copyId = param1.readInt();
         this.count = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("CopyPlayerInfo::encode not implemented");
      }
   }
}

