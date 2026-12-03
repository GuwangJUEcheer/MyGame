package com.mxw.skills.effects
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.MovieClip;
   
   public class EffectHandler
   {
      
      protected var _container:MovieClip;
      
      protected var _list:Array = [];
      
      public function EffectHandler()
      {
         super();
      }
      
      public static function getInstance() : EffectHandler
      {
         return InstanceManager.createSingletonInstance(EffectHandler);
      }
      
      public function get container() : MovieClip
      {
         return this._container;
      }
      
      public function add(param1:IEffect) : void
      {
         this._list.push(param1);
         param1.movieDO.mouseEnabled = false;
         param1.movieDO.mouseChildren = false;
         this._container.addChild(param1.movieDO);
      }
      
      public function set container(param1:MovieClip) : void
      {
         this._container = param1;
         this._container.mouseEnabled = this._container.mouseChildren = false;
      }
      
      public function remove(param1:IEffect) : void
      {
         var _loc2_:int = this._list.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._list.splice(_loc2_,1);
            this._container.removeChild(param1.movieDO);
         }
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < this._list.length)
         {
            (this._list[_loc2_] as IEffect).tick(param1);
            _loc2_++;
         }
      }
   }
}

