package com.mxw.data
{
   import com.mxw.data.utils.Uint64;
   import flash.utils.ByteArray;
   
   public dynamic class NoteInfo implements ISerializable
   {
      
      public var message:String;
      
      public var from:String;
      
      public var noteid:int;
      
      public var timestamp:Number;
      
      public function NoteInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.noteid = param1.readInt();
         this.from = param1.readUTF();
         this.message = param1.readUTF();
         var _loc2_:Uint64 = new Uint64();
         _loc2_.decode(param1);
         this.timestamp = _loc2_.value;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

