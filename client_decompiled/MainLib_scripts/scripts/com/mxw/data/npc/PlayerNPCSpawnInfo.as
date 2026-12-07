package com.mxw.data.npc
{
   import com.mxw.data.CharacterLook;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class PlayerNPCSpawnInfo extends CharacterLook
   {
      
      public var npcId:int;
      
      public var npcName:String;
      
      public function PlayerNPCSpawnInfo()
      {
         super();
      }
      
      override public function decode(param1:ByteArray) : void
      {
         this.npcId = param1.readUnsignedInt();
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.npcName = _loc2_.value;
         super.decode(param1);
      }
   }
}

