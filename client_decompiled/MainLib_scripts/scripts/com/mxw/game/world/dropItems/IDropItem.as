package com.mxw.game.world.dropItems
{
   import flash.geom.Point;
   
   public interface IDropItem
   {
      
      function get ownerCharId() : int;
      
      function get dropFrom() : Point;
      
      function get dropTo() : Point;
      
      function get itemid() : int;
      
      function get itemObjId() : int;
   }
}

