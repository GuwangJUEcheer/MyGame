package com.mxw.data.copy
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class CopyPlayerInfo implements ISerializable
   {
      
      public var level:int = 0;
      
      public var name:String = null;
      
      public var familyName:String = null;
      
      public var charId:int = 0;
      
      public var stat:int = 0;
      
      public var jobId:int = 0;
      
      public var face:int = 0;
      
      public function CopyPlayerInfo()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("CopyPlayerInfo::encode not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.face = param1.readInt();
         this.name = param1.readUTF();
         this.level = param1.readInt();
         this.jobId = param1.readInt();
         this.familyName = param1.readUTF();
         this.stat = param1.readInt();
      }
   }
}

