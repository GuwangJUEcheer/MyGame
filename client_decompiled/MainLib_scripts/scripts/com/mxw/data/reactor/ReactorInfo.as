package com.mxw.data.reactor
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class ReactorInfo implements ISerializable
   {
      
      public var reactorId:int;
      
      public var postion:Point = new Point();
      
      public var reactorState:int;
      
      public var stance:int = 0;
      
      public var objectId:int;
      
      public function ReactorInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.reactorId = param1.readInt();
         this.reactorState = param1.readByte();
         this.postion.x = param1.readShort();
         this.postion.y = param1.readShort();
         this.stance = param1.readShort();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

