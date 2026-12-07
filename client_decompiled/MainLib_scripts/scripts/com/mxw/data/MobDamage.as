package com.mxw.data
{
   import com.mxw.data.utils.MobDamageItem;
   import flash.utils.ByteArray;
   
   public class MobDamage implements ISerializable
   {
      
      public var damages:Array = [];
      
      public var mobId:int;
      
      public var alive:Boolean;
      
      public function MobDamage(param1:int = 0)
      {
         super();
         this.damages.length = param1;
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         this.mobId = param1.readInt();
         this.alive = param1.readBoolean();
         var _loc2_:int = 0;
         while(_loc2_ < this.damages.length)
         {
            _loc3_ = param1.readInt();
            _loc4_ = param1.readByte();
            this.damages[_loc2_] = new MobDamageItem(_loc3_,_loc4_);
            _loc2_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:MobDamageItem = null;
         param1.writeInt(this.mobId);
         param1.writeByte(this.alive ? 1 : 0);
         var _loc2_:int = 0;
         while(_loc2_ < this.damages.length)
         {
            _loc3_ = this.damages[_loc2_];
            param1.writeInt(_loc3_.damage);
            param1.writeByte(_loc3_.bsk);
            _loc2_++;
         }
      }
   }
}

