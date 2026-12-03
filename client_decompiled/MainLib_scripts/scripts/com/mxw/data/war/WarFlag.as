package com.mxw.data.war
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class WarFlag implements ISerializable
   {
      
      public var color:int = 0;
      
      public var position:Point;
      
      public var mapid:int;
      
      public var objectId:int;
      
      public function WarFlag()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.objectId = param1.readInt();
         this.mapid = param1.readInt();
         var _loc2_:int = param1.readShort();
         var _loc3_:int = param1.readShort();
         this.position = new Point(_loc2_,_loc3_);
         this.color = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
      }
   }
}

