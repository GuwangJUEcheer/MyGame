package com.mxw.data.attribute
{
   import com.mxw.data.ISerializable;
   import flash.utils.ByteArray;
   
   public class SubAttribute implements ISerializable
   {
      
      private var attrs:Array = null;
      
      public function SubAttribute()
      {
         super();
         this.attrs = new Array();
         var _loc1_:int = 0;
         while(_loc1_ < 16)
         {
            this.attrs.push(0);
            _loc1_++;
         }
      }
      
      public function setAttr(param1:int, param2:int) : void
      {
         this.attrs[param1] = param2;
      }
      
      public function setDef(param1:int) : void
      {
         this.setAttr(SubAttrType.DEF,param1);
      }
      
      public function getAtkSpeed() : int
      {
         return this.getAttr(SubAttrType.ATK_SPEED);
      }
      
      public function setMaxHp(param1:int) : void
      {
         this.setAttr(SubAttrType.MAXHP,param1);
      }
      
      public function getBsk() : int
      {
         return this.getAttr(SubAttrType.BSK);
      }
      
      public function setAvd(param1:int) : void
      {
         this.setAttr(SubAttrType.AVD,param1);
      }
      
      public function getDef() : int
      {
         return this.getAttr(SubAttrType.DEF);
      }
      
      public function setAtkSpeed(param1:int) : void
      {
         this.setAttr(SubAttrType.ATK_SPEED,param1);
      }
      
      public function removeAttr(param1:int) : int
      {
         var _loc2_:int = int(this.attrs[param1]);
         this.attrs[param1] = 0;
         return _loc2_;
      }
      
      public function setAtk(param1:int) : void
      {
         this.setAttr(SubAttrType.ATK,param1);
      }
      
      public function getAvd() : int
      {
         return this.getAttr(SubAttrType.AVD);
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new Error("not implemented");
      }
      
      public function getMaxHp() : int
      {
         return this.getAttr(SubAttrType.MAXHP);
      }
      
      public function clearAttr() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.attrs.length)
         {
            this.attrs[_loc1_] = 0;
            _loc1_++;
         }
      }
      
      public function setMaxMp(param1:int) : void
      {
         this.setAttr(SubAttrType.MAXMP,param1);
      }
      
      public function getAttr(param1:int) : int
      {
         return this.attrs[param1];
      }
      
      public function getAtk() : int
      {
         return this.getAttr(SubAttrType.ATK);
      }
      
      public function getMaxTp() : int
      {
         return this.getAttr(SubAttrType.MAXTP);
      }
      
      public function getWlkSpeed() : int
      {
         return this.getAttr(SubAttrType.WLK_SPEED);
      }
      
      public function getMaxMp() : int
      {
         return this.getAttr(SubAttrType.MAXMP);
      }
      
      public function setWlkSpeed(param1:int) : void
      {
         this.setAttr(SubAttrType.WLK_SPEED,param1);
      }
      
      public function decode(param1:ByteArray) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         this.attrs = new Array();
         var _loc2_:int = param1.readShort();
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readByte();
            _loc5_ = param1.readShort();
            this.setAttr(_loc4_,_loc5_);
            _loc3_++;
         }
      }
      
      public function setBsk(param1:int) : void
      {
         this.setAttr(SubAttrType.BSK,param1);
      }
      
      public function setMaxTp(param1:int) : void
      {
         this.setAttr(SubAttrType.MAXTP,param1);
      }
   }
}

