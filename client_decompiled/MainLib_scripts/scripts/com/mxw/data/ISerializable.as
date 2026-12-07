package com.mxw.data
{
   import flash.utils.ByteArray;
   
   public interface ISerializable
   {
      
      function decode(param1:ByteArray) : void;
      
      function encode(param1:ByteArray) : void;
   }
}

