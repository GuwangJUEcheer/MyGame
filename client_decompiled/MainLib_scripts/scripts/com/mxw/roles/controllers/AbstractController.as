package com.mxw.roles.controllers
{
   import com.mxw.roles.AbstractLifeObject;
   
   public class AbstractController
   {
      
      protected var _target:AbstractLifeObject;
      
      public function AbstractController()
      {
         super();
      }
      
      public function get target() : AbstractLifeObject
      {
         return this._target;
      }
      
      public function set target(param1:AbstractLifeObject) : void
      {
         this._target = param1;
      }
      
      public function tick(param1:int) : void
      {
      }
      
      public function tickEnd(param1:int) : void
      {
      }
   }
}

