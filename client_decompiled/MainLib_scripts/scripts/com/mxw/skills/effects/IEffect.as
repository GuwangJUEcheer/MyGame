package com.mxw.skills.effects
{
   import flash.display.DisplayObjectContainer;
   
   public interface IEffect
   {
      
      function get movieDO() : DisplayObjectContainer;
      
      function tick(param1:int) : void;
   }
}

