package com.mxw.skills.effects.mist
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.skill.MistSpawnInfo;
   import flash.display.MovieClip;
   
   public class MistHandler
   {
      
      protected var _container:MovieClip;
      
      protected var _movieDict:Object = {};
      
      protected var _list:Array = [];
      
      protected var _dataDict:Object = {};
      
      public function MistHandler()
      {
         super();
      }
      
      public static function getInstance() : MistHandler
      {
         return InstanceManager.createSingletonInstance(MistHandler);
      }
      
      public function get container() : MovieClip
      {
         return this._container;
      }
      
      public function add(param1:MistSpawnInfo) : void
      {
         var _loc2_:int = param1.mistObjectId;
         this._dataDict[_loc2_] = param1;
         this._movieDict[_loc2_] = Mist.from(param1);
         this._container.addChild(this._movieDict[_loc2_]);
      }
      
      public function set container(param1:MovieClip) : void
      {
         this._container = param1;
      }
      
      public function remove(param1:int) : void
      {
         this._container.removeChild(this._movieDict[param1]);
         delete this._dataDict[param1];
         delete this._movieDict[param1];
      }
      
      public function removeAll() : void
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._movieDict)
         {
            this.remove(_loc1_);
         }
      }
   }
}

