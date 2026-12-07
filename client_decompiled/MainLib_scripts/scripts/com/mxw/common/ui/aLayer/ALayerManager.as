package com.mxw.common.ui.aLayer
{
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   
   public class ALayerManager extends EventDispatcher implements ITick
   {
      
      public static const SORT_TIME:int = 50;
      
      public var container:DisplayObjectContainer;
      
      private var _sortLeftTime:int = 0;
      
      public var layerAry:Array = [];
      
      public function ALayerManager(param1:IEventDispatcher = null)
      {
         super(param1);
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            this.layerAry.push(new ALayer(_loc2_));
            _loc2_++;
         }
      }
      
      public static function getInstance() : ALayerManager
      {
         return InstanceManager.createSingletonInstance(ALayerManager) as ALayerManager;
      }
      
      public function tick(param1:int) : void
      {
         if(this._sortLeftTime > 0)
         {
            this._sortLeftTime -= param1;
         }
         else
         {
            this._sortLeftTime = SORT_TIME;
         }
      }
      
      public function getALayer(param1:int) : ALayer
      {
         if(param1 >= 0 && param1 < 8)
         {
            return this.layerAry[param1] as ALayer;
         }
         return null;
      }
      
      public function removeChildPrivate(param1:ALayer, param2:IALayerItem) : void
      {
         var _loc3_:int = 0;
         if(param2.inLayerNow && param2.aLayerIndex == param1.index)
         {
            _loc3_ = param2.aLayerDepth + 1;
            while(_loc3_ < param1.length)
            {
               --(param1[_loc3_] as IALayerItem).aLayerDepth;
               _loc3_++;
            }
            param1.splice(param2.aLayerDepth,1);
            this.container.removeChild(param2 as DisplayObject);
            param2.aLayerDepth = -1;
            param2.aLayerIndex = -1;
            param2.inLayerNow = false;
            if(param2.aLayerType == ALayerType.BOTTOM)
            {
               --param1.rankIndex;
               --param1.topIndex;
            }
            else if(param2.aLayerType == ALayerType.RANKCHAR)
            {
               --param1.topIndex;
            }
            else if(param2.aLayerType == ALayerType.RANKITEMS)
            {
               --param1.topIndex;
            }
         }
      }
      
      public function clear() : void
      {
         var _loc2_:IALayerItem = null;
         var _loc1_:int = 0;
         while(_loc1_ < 8)
         {
            this.getALayer(_loc1_).clear();
            _loc1_++;
         }
         while(this.container.numChildren > 0)
         {
            _loc2_ = this.container.getChildAt(0) as IALayerItem;
            _loc2_.inLayerNow = false;
            this.container.removeChildAt(0);
         }
      }
      
      protected function addChildWithOutRemove(param1:ALayer, param2:IALayerItem) : void
      {
         var _loc5_:* = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:IALayerItem = null;
         param2.aLayerIndex = param1.index;
         param2.inLayerNow = true;
         var _loc3_:* = 0;
         var _loc4_:int = 0;
         if(param2.aLayerType == ALayerType.BOTTOM)
         {
            _loc6_ = param1.rankIndex;
            _loc5_ = int(param1.length);
            while(_loc5_ > _loc6_)
            {
               param1[_loc5_] = param1[_loc5_ - 1];
               ++(param1[_loc5_] as IALayerItem).aLayerDepth;
               _loc5_--;
            }
            param1[_loc6_] = param2;
            param2.aLayerDepth = _loc6_;
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ < param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_ += _loc6_;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
            ++param1.rankIndex;
            ++param1.topIndex;
         }
         else if(param2.aLayerType == ALayerType.RANKCHAR)
         {
            _loc7_ = param1.rankIndex;
            while(_loc7_ < param1.topIndex)
            {
               _loc8_ = param1[_loc7_];
               if(_loc8_ == null)
               {
                  break;
               }
               if(_loc8_.foothodY > param2.foothodY || _loc8_.foothodY == param2.foothodY && _loc8_.aLayerType > ALayerType.RANKCHAR)
               {
                  break;
               }
               _loc7_++;
            }
            _loc5_ = int(param1.length);
            while(_loc5_ > _loc7_)
            {
               param1[_loc5_] = param1[_loc5_ - 1];
               ++(param1[_loc5_] as IALayerItem).aLayerDepth;
               _loc5_--;
            }
            param1[_loc7_] = param2;
            param2.aLayerDepth = _loc7_;
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ < param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_ += _loc7_;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
            ++param1.topIndex;
         }
         else if(param2.aLayerType == ALayerType.RANKPLAYER)
         {
            _loc7_ = param1.rankIndex;
            while(_loc7_ < param1.topIndex)
            {
               _loc8_ = param1[_loc7_];
               if(_loc8_ == null)
               {
                  break;
               }
               if(_loc8_.foothodY > param2.foothodY || _loc8_.foothodY == param2.foothodY && _loc8_.aLayerType > ALayerType.RANKPLAYER)
               {
                  break;
               }
               _loc7_++;
            }
            _loc5_ = int(param1.length);
            while(_loc5_ > _loc7_)
            {
               param1[_loc5_] = param1[_loc5_ - 1];
               ++(param1[_loc5_] as IALayerItem).aLayerDepth;
               _loc5_--;
            }
            param1[_loc7_] = param2;
            param2.aLayerDepth = _loc7_;
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ < param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_ += _loc7_;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
            ++param1.topIndex;
         }
         else if(param2.aLayerType == ALayerType.RANKNPC)
         {
            _loc7_ = param1.rankIndex;
            while(_loc7_ < param1.topIndex)
            {
               _loc8_ = param1[_loc7_];
               if(_loc8_ == null)
               {
                  break;
               }
               if(_loc8_.foothodY >= param2.foothodY)
               {
                  break;
               }
               _loc7_++;
            }
            _loc5_ = int(param1.length);
            while(_loc5_ > _loc7_)
            {
               param1[_loc5_] = param1[_loc5_ - 1];
               ++(param1[_loc5_] as IALayerItem).aLayerDepth;
               _loc5_--;
            }
            param1[_loc7_] = param2;
            param2.aLayerDepth = _loc7_;
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ < param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_ += _loc7_;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
            ++param1.topIndex;
         }
         else if(param2.aLayerType == ALayerType.RANKITEMS)
         {
            _loc7_ = param1.rankIndex;
            while(_loc7_ < param1.topIndex)
            {
               _loc8_ = param1[_loc7_];
               if(_loc8_ == null)
               {
                  break;
               }
               if(_loc8_.foothodY > param2.foothodY)
               {
                  break;
               }
               _loc7_++;
            }
            _loc5_ = int(param1.length);
            while(_loc5_ > _loc7_)
            {
               param1[_loc5_] = param1[_loc5_ - 1];
               ++(param1[_loc5_] as IALayerItem).aLayerDepth;
               _loc5_--;
            }
            param1[_loc7_] = param2;
            param2.aLayerDepth = _loc7_;
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ < param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_ += _loc7_;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
            ++param1.topIndex;
         }
         else
         {
            param2.aLayerDepth = param1.length;
            param1.push(param2);
            _loc3_ = 0;
            _loc4_ = 0;
            while(_loc4_ <= param1.index)
            {
               _loc3_ += this.getALayer(_loc4_).length;
               _loc4_++;
            }
            _loc3_--;
            this.container.addChildAt(param2 as DisplayObject,_loc3_);
         }
      }
      
      public function addChild(param1:ALayer, param2:IALayerItem) : void
      {
         if(Boolean(param1) && Boolean(param2))
         {
            if(param2.inLayerNow)
            {
               this.removeChildPrivate(this.getALayer(param2.aLayerIndex),param2);
            }
            this.addChildWithOutRemove(param1,param2);
         }
      }
      
      public function removeChild(param1:IALayerItem) : void
      {
         if(param1.inLayerNow)
         {
            this.removeChildPrivate(this.getALayer(param1.aLayerIndex),param1);
         }
      }
   }
}

