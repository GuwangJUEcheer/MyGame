package com.mxw.data.card
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CardLevelInfo implements ISerializable
   {
      
      public var finish:Boolean = false;
      
      public var nodeId:int = 0;
      
      public function CardLevelInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.nodeId = param1.readInt();
         this.finish = param1.readBoolean();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

