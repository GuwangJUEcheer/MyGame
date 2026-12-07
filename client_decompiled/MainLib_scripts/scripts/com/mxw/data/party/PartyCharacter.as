package com.mxw.data.party
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class PartyCharacter implements ISerializable
   {
      
      public var familly:String = "";
      
      public var level:int = 0;
      
      public var mapId:int = 0;
      
      public var partyCharName:String = "";
      
      public var face:int = 0;
      
      public var channelIndex:int = -2;
      
      public var partyCharId:int = 0;
      
      public var jobId:int = 0;
      
      public function PartyCharacter()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.partyCharId = param1.readInt();
         this.partyCharName = param1.readUTF();
         this.jobId = param1.readInt();
         this.level = param1.readInt();
         this.familly = param1.readUTF();
         this.channelIndex = param1.readInt();
         this.mapId = param1.readInt();
         this.face = param1.readInt();
      }
   }
}

