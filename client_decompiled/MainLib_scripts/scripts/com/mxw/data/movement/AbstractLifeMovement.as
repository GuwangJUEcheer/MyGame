package com.mxw.data.movement
{
   import flash.errors.IllegalOperationError;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   
   public class AbstractLifeMovement implements LifeMovement
   {
      
      protected var type_:int;
      
      protected var duration_:int;
      
      protected var newState_:int;
      
      protected var position_:Point;
      
      public function AbstractLifeMovement(param1:int = 0, param2:Point = null, param3:int = 0, param4:int = 0)
      {
         super();
         this.position_ = param2 == null ? new Point() : param2;
         this.duration_ = param3;
         this.newState_ = param4;
         this.type_ = param1;
      }
      
      public function encode(param1:ByteArray) : void
      {
         throw new IllegalOperationError("abstract method AbstractLifeMovement.encode");
      }
      
      public function get position() : Point
      {
         return this.position_;
      }
      
      public function get newState() : int
      {
         return this.newState_;
      }
      
      public function get duration() : int
      {
         return this.duration_;
      }
      
      public function decode(param1:ByteArray) : void
      {
         throw new IllegalOperationError("abstract method AbstractLifeMovement.decode");
      }
      
      public function get type() : int
      {
         return this.type_;
      }
   }
}

