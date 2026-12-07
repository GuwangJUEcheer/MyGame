package com.mxw.data.pk
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PkCharInfo implements ISerializable
   {
      
      public var pkCDSeconds:int = 0;
      
      public var continueSucc:int = 0;
      
      public var pkMaxCount:int = 0;
      
      public var pkCount:int = 0;
      
      public var awardRemainSeconds:int = 0;
      
      public function PkCharInfo()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.pkCount = param1.readInt();
         this.pkMaxCount = param1.readInt();
         this.pkCDSeconds = param1.readInt();
         this.continueSucc = param1.readInt();
         this.awardRemainSeconds = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.pkCount);
         param1.writeInt(this.pkMaxCount);
         param1.writeInt(this.pkCDSeconds);
         param1.writeInt(this.continueSucc);
         param1.writeInt(this.awardRemainSeconds);
      }
   }
}

