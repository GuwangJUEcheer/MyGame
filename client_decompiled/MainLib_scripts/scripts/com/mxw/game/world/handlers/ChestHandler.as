package com.mxw.game.world.handlers
{
   import com.mxw.Chest;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.baoxiang.BaoXiang;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class ChestHandler
   {
      
      private var _items:Dictionary;
      
      public function ChestHandler()
      {
         super();
         this._items = new Dictionary();
      }
      
      public static function getInstance() : ChestHandler
      {
         return InstanceManager.createSingletonInstance(ChestHandler);
      }
      
      public function add(param1:BaoXiang) : void
      {
         var _loc2_:Chest = null;
         if(!this._items[param1.objId])
         {
            _loc2_ = new Chest(param1.objId,new Point(param1.pos_x,param1.pos_y));
            _loc2_.update(param1.open);
            this._items[param1.objId] = _loc2_;
         }
      }
      
      public function remove(param1:int) : void
      {
         var _loc2_:Chest = this._items[param1];
         if(_loc2_ != null)
         {
            _loc2_.release();
            delete this._items[param1];
         }
      }
      
      public function get(param1:int) : Chest
      {
         var _loc2_:Chest = null;
         for each(_loc2_ in this._items)
         {
            if(_loc2_.objectId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function release() : void
      {
         var _loc1_:Chest = null;
         for each(_loc1_ in this._items)
         {
            _loc1_.release();
            delete this._items[_loc1_.objectId];
         }
      }
      
      public function update(param1:int, param2:Boolean) : void
      {
         var _loc3_:Chest = this.get(param1);
         if(_loc3_ != null)
         {
            _loc3_.update(param2);
         }
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:Chest = null;
         for each(_loc2_ in this._items)
         {
            _loc2_.tick(param1);
         }
      }
   }
}

