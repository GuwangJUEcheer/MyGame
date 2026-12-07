package com.mxw.data.utils
{
   import flash.utils.ByteArray;
   
   public class DataUtil
   {
      
      public function DataUtil()
      {
         super();
      }
      
      public static function writeObjectAsBuffer(param1:ByteArray, param2:*) : void
      {
         if(param2 == null)
         {
            param1.writeShort(0);
            return;
         }
         var _loc3_:ByteArray = new ByteArray();
         _loc3_.writeObject(param2);
         _loc3_.compress();
         if(_loc3_.length <= 4 * 1024)
         {
            param1.writeShort(_loc3_.length);
            param1.writeBytes(_loc3_,0,_loc3_.length);
            return;
         }
         param1.writeShort(0);
         throw new Error("obj length = " + _loc3_.length);
      }
      
      public static function writeObjectAsUncompressedBuffer(param1:ByteArray, param2:*) : void
      {
         if(param2 == null)
         {
            param1.writeShort(0);
            return;
         }
         var _loc3_:ByteArray = new ByteArray();
         _loc3_.writeObject(param2);
         if(_loc3_.length <= 4 * 1024)
         {
            param1.writeShort(_loc3_.length);
            param1.writeBytes(_loc3_,0,_loc3_.length);
            return;
         }
         param1.writeShort(0);
         throw new Error("obj length = " + _loc3_.length);
      }
      
      public static function readObjectFromBuffer(param1:ByteArray) : *
      {
         if(param1 == null || param1.length == 0)
         {
            return null;
         }
         param1.position = 0;
         param1.uncompress();
         return param1.readObject();
      }
      
      public static function readBufferAsObject(param1:ByteArray) : *
      {
         var _loc2_:int = 0;
         var _loc3_:ByteArray = null;
         if(param1.bytesAvailable > 0)
         {
            _loc2_ = param1.readShort();
            if(_loc2_ == 0)
            {
               return null;
            }
            _loc3_ = new ByteArray();
            param1.readBytes(_loc3_,0,_loc2_);
            return readObjectFromBuffer(_loc3_);
         }
         return null;
      }
   }
}

