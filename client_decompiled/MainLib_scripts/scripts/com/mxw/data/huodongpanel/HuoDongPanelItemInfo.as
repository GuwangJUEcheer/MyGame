package com.mxw.data.huodongpanel
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class HuoDongPanelItemInfo implements ISerializable
   {
      
      public var max:int = 0;
      
      public var open:Boolean = false;
      
      public var value:int = -1;
      
      public var index:int = 0;
      
      public var fuben:Boolean = false;
      
      public function HuoDongPanelItemInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.index = param1.readInt();
         this.value = param1.readInt();
         this.max = param1.readInt();
         this.fuben = param1.readBoolean();
         this.open = param1.readBoolean();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

