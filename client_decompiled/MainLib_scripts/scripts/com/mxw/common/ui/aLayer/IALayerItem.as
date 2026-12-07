package com.mxw.common.ui.aLayer
{
   public interface IALayerItem
   {
      
      function get aLayerType() : int;
      
      function get aLayerIndex() : int;
      
      function get aLayerDepth() : int;
      
      function set aLayerIndex(param1:int) : void;
      
      function set aLayerDepth(param1:int) : void;
      
      function get inLayerNow() : Boolean;
      
      function get foothodY() : int;
      
      function set inLayerNow(param1:Boolean) : void;
   }
}

