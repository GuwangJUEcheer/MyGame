package com.mxw.data.skill
{
   import com.mxw.data.ISerializable;
   import com.mxw.data.utils.DataProtector;
   import flash.utils.ByteArray;
   
   public class SkillInfo implements ISerializable
   {
      
      private var _dataProtector:DataProtector;
      
      public function SkillInfo()
      {
         super();
         this._dataProtector = new DataProtector(3);
      }
      
      public function get masterLevel() : int
      {
         return this._dataProtector.readIndex(2);
      }
      
      public function set masterLevel(param1:int) : void
      {
         this._dataProtector.writeIndex(2,param1);
      }
      
      public function set skillLevel(param1:int) : void
      {
         this._dataProtector.writeIndex(1,param1);
      }
      
      public function checkMemory() : Boolean
      {
         return this._dataProtector.checkMemory();
      }
      
      public function decode(param1:ByteArray) : void
      {
         this.id = param1.readInt();
         this.skillLevel = param1.readInt();
         this.masterLevel = param1.readInt();
      }
      
      public function get ce() : Boolean
      {
         return this._dataProtector.ce;
      }
      
      public function get skillLevel() : int
      {
         return this._dataProtector.readIndex(1);
      }
      
      public function set id(param1:int) : void
      {
         this._dataProtector.writeIndex(0,param1);
      }
      
      public function get jobId() : int
      {
         return this.id / 10000;
      }
      
      public function get id() : int
      {
         return this._dataProtector.readIndex(0);
      }
      
      public function encode(param1:ByteArray) : void
      {
         param1.writeInt(this.id);
         param1.writeInt(this.skillLevel);
         param1.writeInt(this.masterLevel);
      }
   }
}

