package com.mxw.uifl.api
{
   import flash.utils.Dictionary;
   
   public interface IMenuPane
   {
      
      function setShortcutKeyData(param1:Dictionary) : void;
      
      function setDefaultSkill(param1:int, param2:int) : void;
      
      function setPetSkill(param1:Array) : void;
      
      function updateShortcutKeyDataCount(param1:int, param2:int, param3:int) : void;
      
      function setBreath(param1:int) : void;
      
      function setEXP(param1:Number, param2:Number) : void;
      
      function setCoolDownEffect(param1:int, param2:int, param3:int, param4:int) : void;
   }
}

