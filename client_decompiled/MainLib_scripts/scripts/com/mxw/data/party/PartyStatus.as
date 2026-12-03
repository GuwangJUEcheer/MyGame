package com.mxw.data.party
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.ArrayCodec;
   import flash.utils.ByteArray;
   
   public class PartyStatus implements ISerializable
   {
      
      public var partyId:int;
      
      public var leaderId:int;
      
      public var partyCharacters:Array = [];
      
      public var partyName:String;
      
      public function PartyStatus()
      {
         super();
      }
      
      public function getPlayerIdOnline() : Array
      {
         var _loc1_:Array = null;
         var _loc2_:PartyCharacter = null;
         if(Boolean(this.partyCharacters) && this.partyCharacters.length > 0)
         {
            _loc1_ = [];
            for each(_loc2_ in this.partyCharacters)
            {
               if(_loc2_.partyCharId != 0)
               {
                  _loc1_.push(_loc2_.partyCharId);
               }
            }
            return _loc1_;
         }
         return null;
      }
      
      public function clear() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < 6)
         {
            this.partyCharacters[_loc1_] = new PartyCharacter();
            _loc1_++;
         }
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.partyId = param1.readInt();
         this.leaderId = param1.readInt();
         this.partyName = param1.readUTF();
         var _loc2_:ArrayCodec = new ArrayCodec(PartyCharacter);
         _loc2_.decode(param1);
         this.partyCharacters = _loc2_.value;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
   }
}

