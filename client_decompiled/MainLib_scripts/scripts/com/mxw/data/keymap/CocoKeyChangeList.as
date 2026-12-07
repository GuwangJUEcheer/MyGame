package com.mxw.data.keymap
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class CocoKeyChangeList extends Array implements ISerializable
   {
      
      public function CocoKeyChangeList()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc2_:CocoKeyChange = null;
         param1.writeInt(this.length);
         for each(_loc2_ in this)
         {
            _loc2_.encode(param1);
         }
      }
   }
}

