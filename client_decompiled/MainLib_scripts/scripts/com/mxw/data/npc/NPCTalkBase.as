package com.mxw.data.npc
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.StringCodec;
   import flash.utils.ByteArray;
   
   public class NPCTalkBase implements ISerializable
   {
      
      public var npcId:int;
      
      public var npcWords:String;
      
      public var talk:String;
      
      public function NPCTalkBase()
      {
         super();
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.npcId = param1.readInt();
         var _loc2_:StringCodec = new StringCodec();
         _loc2_.decode(param1);
         this.talk = _loc2_.value;
         _loc2_.decode(param1);
         this.npcWords = _loc2_.value;
      }
   }
}

