package com.mxw.data.movement
{
   import com.mxw.data.ISerializable;
   import flash.geom.Point;
   
   public interface LifeMovementFragment extends ISerializable
   {
      
      function get position() : Point;
   }
}

