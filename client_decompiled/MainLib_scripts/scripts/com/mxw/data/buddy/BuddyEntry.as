package com.mxw.data.buddy
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class BuddyEntry implements ISerializable
   {
      
      public var gender:int;
      
      public var characterId:int = 0;
      
      public var name:String = "";
      
      public var charLevel:int;
      
      public var visible:Boolean = false;
      
      public var jobId:int;
      
      public var face:int = 0;
      
      public var channelId:int = -1;
      
      public var group:String = " ";
      
      public function BuddyEntry()
      {
         super();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.visible = param1.readBoolean();
         this.characterId = param1.readInt();
         this.name = param1.readUTF();
         this.channelId = param1.readInt();
         this.jobId = param1.readShort();
         this.charLevel = param1.readShort();
         this.gender = param1.readShort();
         this.face = param1.readInt();
      }
      
      public function get isOnline() : Boolean
      {
         return this.channelId >= 0;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function setOffline() : void
      {
         this.channelId = -1;
      }
   }
}

