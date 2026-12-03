package com.mxw.data.party
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PartyMemberStats implements ISerializable
   {
      
      public var maxMp:int;
      
      public var maxHp:int;
      
      public var charId:int;
      
      public var currMp:int;
      
      public var currHp:int;
      
      public function PartyMemberStats()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.charId = param1.readInt();
         this.currHp = param1.readInt();
         this.maxHp = param1.readInt();
         this.currMp = param1.readInt();
         this.maxMp = param1.readInt();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

