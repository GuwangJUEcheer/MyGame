package com.mxw.uifl.api
{
   public interface ISmallMapWindow
   {
      
      function addNpc(param1:Object) : void;
      
      function setPlayerPosition(param1:Number, param2:Number) : void;
      
      function getMapHeight() : int;
      
      function setCharsData(param1:Array) : void;
      
      function getMapWidth() : int;
      
      function setMap(param1:Object, param2:Array = null) : void;
      
      function setData(param1:Object = null, param2:Array = null, param3:Array = null) : void;
      
      function setPlayerData(param1:Object) : void;
      
      function setNpcsData(param1:Object) : void;
   }
}

