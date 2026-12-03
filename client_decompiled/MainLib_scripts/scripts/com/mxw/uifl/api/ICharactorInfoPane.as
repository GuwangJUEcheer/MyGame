package com.mxw.uifl.api
{
   import flash.display.MovieClip;
   
   public interface ICharactorInfoPane
   {
      
      function setLevel(param1:int) : void;
      
      function setCharacterImage(param1:MovieClip) : void;
      
      function setMP(param1:int, param2:int) : void;
      
      function setHP(param1:int, param2:int) : void;
      
      function setData(param1:Object) : void;
      
      function setTroopCaptainIcon() : void;
      
      function setProfession(param1:String) : void;
      
      function removeTroopCaptainIcon() : void;
   }
}

