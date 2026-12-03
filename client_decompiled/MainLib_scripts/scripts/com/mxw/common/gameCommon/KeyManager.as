package com.mxw.common.gameCommon
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.*;
   import flash.events.*;
   import flash.text.TextField;
   import flash.text.TextFieldType;
   
   public class KeyManager extends EventDispatcher
   {
      
      private var _enabled:Boolean = true;
      
      private var _root:Stage;
      
      private var _state:Array = new Array();
      
      public function KeyManager()
      {
         super();
      }
      
      public static function getInstance() : KeyManager
      {
         return InstanceManager.createSingletonInstance(KeyManager);
      }
      
      public function setKeyEnable(param1:uint) : void
      {
         this._state[param1] = false;
      }
      
      public function get enabled() : Boolean
      {
         return this._enabled;
      }
      
      public function allKeyDown(... rest) : Boolean
      {
         var _loc2_:uint = 0;
         while(_loc2_ < rest.length)
         {
            if(!this.isDown(rest[_loc2_]))
            {
               return false;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function set enabled(param1:Boolean) : void
      {
         this._enabled = param1;
      }
      
      public function isDown(param1:uint) : Boolean
      {
         return this._state[param1] == true;
      }
      
      public function anyKeyDown(... rest) : Boolean
      {
         var _loc2_:uint = 0;
         while(_loc2_ < rest.length)
         {
            if(this.isDown(rest[_loc2_]))
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function initRoot(param1:Stage) : void
      {
         this._root = param1;
         param1.addEventListener(KeyboardEvent.KEY_DOWN,this.onKeyDown);
         param1.addEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
         param1.addEventListener(FocusEvent.FOCUS_OUT,this.onFocusOut);
         param1.addEventListener(FocusEvent.FOCUS_IN,this.onFocusIn);
      }
      
      private function onKeyDown(param1:KeyboardEvent) : void
      {
         if(this._root.focus is TextField)
         {
            if((this._root.focus as TextField).type == TextFieldType.INPUT)
            {
               return;
            }
         }
         this._state[param1.keyCode] = true;
         dispatchEvent(param1);
      }
      
      private function onKeyUp(param1:KeyboardEvent) : void
      {
         if(this._root.focus is TextField)
         {
            if((this._root.focus as TextField).type == TextFieldType.INPUT)
            {
               return;
            }
         }
         this._state[param1.keyCode] = false;
         dispatchEvent(param1);
      }
      
      private function onFocusOut(param1:FocusEvent) : void
      {
         this._state = [];
      }
      
      private function onFocusIn(param1:FocusEvent) : void
      {
      }
   }
}

