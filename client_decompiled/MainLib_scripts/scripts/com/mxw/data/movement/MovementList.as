package com.mxw.data.movement
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public dynamic class MovementList extends Array implements ISerializable
   {
      
      public function MovementList(param1:int = 0)
      {
         super(param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:LifeMovementFragment = null;
         this.length = 0;
         var _loc2_:int = int(param1.readUnsignedByte());
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readByte();
            --param1.position;
            if(MovementType.NORMAL == _loc4_)
            {
               _loc5_ = new AbsoluteLifeMovement();
            }
            else if(MovementType.RELATIVE == _loc4_)
            {
               _loc5_ = new RelativeLifeMovement();
            }
            else if(MovementType.TELEPORT == _loc4_)
            {
               _loc5_ = new TeleportMovement();
            }
            else
            {
               if(MovementType.JUMPDOWN != _loc4_)
               {
                  throw new Error("unknown type");
               }
               _loc5_ = new JumpDownMovement();
            }
            _loc5_.decode(param1);
            this.push(_loc5_);
            _loc3_++;
         }
      }
      
      public function encode(param1:ByteArray) : void
      {
         var _loc3_:LifeMovementFragment = null;
         param1.writeByte(this.length);
         var _loc2_:int = 0;
         while(_loc2_ < this.length)
         {
            _loc3_ = this[_loc2_] as LifeMovementFragment;
            _loc3_.encode(param1);
            _loc2_++;
         }
      }
   }
}

