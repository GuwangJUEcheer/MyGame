package com.mxw.data.baoxiang
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BaoXiang implements ISerializable
   {
      
      public var open:Boolean = false;
      
      public var pos_x:int = 0;
      
      public var pos_y:int = 0;
      
      public var objId:int = 0;
      
      public var id:int = 0;
      
      public function BaoXiang()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objId = param1.readInt();
         this.id = param1.readInt();
         this.open = param1.readBoolean();
         this.pos_x = param1.readShort();
         this.pos_y = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

