package com.mxw.data.movement
{
   public interface LifeMovement extends LifeMovementFragment
   {
      
      function get newState() : int;
      
      function get type() : int;
      
      function get duration() : int;
   }
}

