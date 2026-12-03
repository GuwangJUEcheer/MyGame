package com.mxw.skills.effects.hit
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.MovieClip;
   
   public class SkillHitHandler
   {
      
      private static var _instance:SkillHitHandler;
      
      private static const MAX_ADDS_PER_FRAME:int = 8;
      
      protected var _container:MovieClip;
      
      protected var _list:Array = [];
      
      protected var _pending:Array = [];
      
      protected var _addsThisFrame:int = 0;
      
      public function SkillHitHandler()
      {
         super();
      }
      
      public static function getInstance() : SkillHitHandler
      {
         if(_instance == null)
         {
            _instance = InstanceManager.createSingletonInstance(SkillHitHandler);
         }
         return _instance;
      }
      
      public function get container() : MovieClip
      {
         return this._container;
      }
      
      public function add(param1:SkillHit) : void
      {
         if(this._container != null && this._addsThisFrame < MAX_ADDS_PER_FRAME)
         {
            this.activate(param1);
         }
         else
         {
            this._pending.push(param1);
         }
      }
      
      public function addLazy(param1:Function) : void
      {
         if(param1 == null)
         {
            return;
         }
         if(this._container != null && this._addsThisFrame < MAX_ADDS_PER_FRAME)
         {
            this.activatePending(param1);
         }
         else
         {
            this._pending.push(param1);
         }
      }
      
      public function set container(param1:MovieClip) : void
      {
         var _loc2_:SkillHit = null;
         if(this._container == param1)
         {
            return;
         }
         while(this._list.length > 0)
         {
            _loc2_ = this._list.pop() as SkillHit;
            if(_loc2_ != null && _loc2_.parent != null)
            {
               _loc2_.parent.removeChild(_loc2_);
            }
         }
         this._pending.length = 0;
         this._addsThisFrame = 0;
         this._container = param1;
      }
      
      private function activate(param1:SkillHit) : void
      {
         this._list.push(param1);
         this._container.addChild(param1);
         ++this._addsThisFrame;
      }
      
      private function activatePending(param1:*) : void
      {
         var _loc2_:SkillHit = null;
         var _loc3_:Function = null;
         if(param1 is Function)
         {
            _loc3_ = param1 as Function;
            _loc2_ = _loc3_() as SkillHit;
         }
         else
         {
            _loc2_ = param1 as SkillHit;
         }
         if(_loc2_ != null)
         {
            this.activate(_loc2_);
         }
      }
      
      public function remove(param1:SkillHit) : void
      {
         var _loc2_:int = this._list.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._list.splice(_loc2_,1);
            if(param1.parent != null)
            {
               param1.parent.removeChild(param1);
            }
            return;
         }
         _loc2_ = this._pending.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._pending.splice(_loc2_,1);
         }
      }
      
      public function tick(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc2_:int = MAX_ADDS_PER_FRAME - this._addsThisFrame;
         while(_loc2_ > 0 && this._pending.length > 0 && this._container != null)
         {
            this.activatePending(this._pending.shift());
            _loc2_--;
         }
         _loc3_ = int(this._list.length - 1);
         while(_loc3_ >= 0)
         {
            (this._list[_loc3_] as SkillHit).tick(param1);
            _loc3_--;
         }
         this._addsThisFrame = 0;
      }
   }
}

