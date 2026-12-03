package com.mxw.data.mai
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.attribute.SubAttribute;
   import flash.utils.ByteArray;
   
   public class MaiLevelupInfo implements ISerializable
   {
      
      public var nextAttrGain:SubAttribute;
      
      public var lastAttrGain:SubAttribute;
      
      public var itemId:int;
      
      public var lastListId:int;
      
      public var nextListId:int;
      
      public var zhenqi:int;
      
      public var itemCount:int;
      
      public function MaiLevelupInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.lastListId = param1.readInt();
         this.lastAttrGain = new SubAttribute();
         this.lastAttrGain.decode(param1);
         this.nextListId = param1.readInt();
         this.nextAttrGain = new SubAttribute();
         this.itemId = param1.readInt();
         this.itemCount = param1.readShort();
         this.zhenqi = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

