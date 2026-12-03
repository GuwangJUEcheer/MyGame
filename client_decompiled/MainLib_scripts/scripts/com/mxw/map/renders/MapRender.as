package com.mxw.map.renders
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.aLayer.ALayer;
   import com.mxw.common.ui.aLayer.ALayerManager;
   import com.mxw.map.data.Back;
   import com.mxw.map.data.Group;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.MapObject;
   import com.mxw.map.data.MapTile;
   import com.mxw.map.data.MapTip;
   import com.mxw.map.data.Portal;
   import flash.display.MovieClip;
   import flash.geom.Rectangle;
   import gs.TweenLite;
   
   public class MapRender
   {
      
      private var _container:MovieClip;
      
      protected var tipRenderChar:Array;
      
      private var _data:MapData;
      
      private var startCameraX:int;
      
      public var portalRenders:Array = [];
      
      private var startCameraY:int;
      
      public var tipRenders:Object = {};
      
      public var tickableObjectRenders:Array = null;
      
      protected var tipRenderNoChar:Array;
      
      private var smallMapContainer:MovieClip;
      
      private var am:ALayerManager;
      
      private var amContainer:MovieClip;
      
      private var _backGroups:Array = [];
      
      private var frontContainer:MovieClip;
      
      private var backContainer:MovieClip;
      
      public var objectRenders:Array = [];
      
      public const frameTime:int = 100;
      
      private var _frontBackGroups:Array = [];
      
      public const fps:int = 10;
      
      private var _moveBackGroups:Array = [];
      
      private var addedPortals:Array = [];
      
      protected var _scrollRect:Rectangle;
      
      public var pastTime:int = 0;
      
      public function MapRender()
      {
         super();
         this.am = ALayerManager.getInstance();
      }
      
      public function get container() : MovieClip
      {
         return this._container;
      }
      
      public function set container(param1:MovieClip) : void
      {
         this._container = param1;
         this.backContainer = new MovieClip();
         this._container.addChild(this.backContainer);
         this.smallMapContainer = new MovieClip();
         this._container.addChild(this.smallMapContainer);
         this.amContainer = new MovieClip();
         this.am.container = this.amContainer;
         this._container.addChild(this.amContainer);
         this.frontContainer = new MovieClip();
         this._container.addChild(this.frontContainer);
      }
      
      public function addSmallMap(param1:int) : void
      {
         DisplayUtil.removeAllChildren(this.smallMapContainer);
         var _loc2_:Object = PicTool.getMiniMap(param1);
         _loc2_.image.scaleX = _loc2_.image.scaleY = _loc2_.scale;
         _loc2_.image.x = -_loc2_.centerX;
         _loc2_.image.y = -_loc2_.centerY;
         this.smallMapContainer.addChild(_loc2_.image);
         this.backContainer.alpha = 0;
      }
      
      public function removePortal(param1:int) : void
      {
         var _loc2_:PortalRender = null;
         for each(_loc2_ in this.portalRenders)
         {
            if(_loc2_.data.oid == param1)
            {
               this.getLayer(7).removeChild(_loc2_);
            }
         }
      }
      
      protected function drawGroup() : void
      {
         var _loc1_:Group = null;
         var _loc2_:Object = null;
         var _loc3_:MapTile = null;
         var _loc4_:String = null;
         var _loc5_:ALayer = null;
         var _loc7_:Object = null;
         var _loc8_:MapObject = null;
         var _loc9_:Array = null;
         var _loc10_:MapObjectRender = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:MapTileRender = null;
         var _loc14_:String = null;
         var _loc15_:int = 0;
         var _loc6_:int = 0;
         while(_loc6_ <= 7)
         {
            _loc5_ = this.am.getALayer(_loc6_);
            _loc1_ = this._data.groups[_loc6_];
            _loc7_ = _loc1_.objects;
            _loc9_ = [];
            for each(_loc8_ in _loc7_)
            {
               _loc10_ = new MapObjectRender(_loc8_);
               _loc10_.x = _loc8_.x;
               _loc10_.y = _loc8_.y;
               _loc9_.push(_loc10_);
               this.objectRenders.push(_loc10_);
            }
            _loc9_.sortOn("mapZ",Array.NUMERIC);
            _loc11_ = 0;
            while(_loc11_ < _loc9_.length)
            {
               _loc5_.addChild(_loc9_[_loc11_]);
               _loc11_++;
            }
            _loc2_ = _loc1_.tiles;
            _loc4_ = _loc1_.info.tS;
            _loc12_ = [];
            for(_loc14_ in _loc2_)
            {
               _loc3_ = _loc2_[_loc14_];
               _loc3_.tS = _loc4_;
               _loc13_ = new MapTileRender(_loc3_);
               _loc13_.x = _loc3_.x;
               _loc13_.y = _loc3_.y;
               _loc12_.push(_loc13_);
            }
            _loc12_.sortOn("mapZ",Array.NUMERIC);
            _loc15_ = 0;
            while(_loc15_ < _loc12_.length)
            {
               _loc5_.addChild(_loc12_[_loc15_]);
               _loc15_++;
            }
            _loc12_ = null;
            _loc6_++;
         }
      }
      
      public function tick(param1:int) : void
      {
         this.pastTime += param1;
         if(this.pastTime > this.frameTime)
         {
            this.tickBack(this.pastTime);
            this.tickTile(this.pastTime);
            this.tickPortal(this.pastTime);
            this.tickObject(this.pastTime);
            this.pastTime = 0;
         }
      }
      
      public function get portals() : Array
      {
         return this._data.portals.concat(this.addedPortals);
      }
      
      public function get data() : MapData
      {
         return this._data;
      }
      
      private function tickBack(param1:int) : void
      {
         var _loc3_:MapBackGroup = null;
         var _loc2_:int = 0;
         while(_loc2_ < this._moveBackGroups.length)
         {
            _loc3_ = this._moveBackGroups[_loc2_];
            _loc3_.tick(param1);
            _loc2_++;
         }
      }
      
      protected function addBack(param1:Back) : void
      {
         var _loc2_:MapBackGroup = new MapBackGroup();
         _loc2_.startCameraX = this.startCameraX;
         _loc2_.startCameraY = this.startCameraY;
         _loc2_.initRect(-Config.SCREEN_WIDTH / 2 - 300,Config.SCREEN_WIDTH / 2 + 300,-Config.SCREEN_HEIGHT - 300,0);
         _loc2_.data = param1;
         this.backContainer.addChild(_loc2_);
         this._backGroups.push(_loc2_);
         var _loc3_:int = MathAD.mod(param1.type,8);
         if(_loc3_ > 3)
         {
            this.addTomove(_loc2_);
         }
      }
      
      public function set scrollRect(param1:Rectangle) : void
      {
         var _loc3_:MapBackGroup = null;
         this._scrollRect = param1;
         var _loc2_:int = 0;
         while(_loc2_ < this._backGroups.length)
         {
            _loc3_ = this._backGroups[_loc2_];
            _loc3_.scrollRect = this._scrollRect;
            _loc2_++;
         }
      }
      
      protected function drawTip() : void
      {
         var _loc2_:MapTipRender = null;
         var _loc3_:MapTip = null;
         var _loc4_:String = null;
         var _loc1_:Object = this._data.tips;
         this.tipRenderNoChar = [];
         this.tipRenderChar = [];
         for(_loc4_ in _loc1_)
         {
            _loc3_ = _loc1_[_loc4_];
            _loc2_ = new MapTipRender(_loc3_);
            if(_loc2_.data.type == 0)
            {
               this.tipRenderNoChar.push(_loc2_);
            }
            else
            {
               this.tipRenderChar.push(_loc2_);
            }
            _loc2_.x = _loc3_.x1;
            _loc2_.y = _loc3_.y1;
            this.am.getALayer(0).addChild(_loc2_);
            this.tipRenders[_loc4_] = _loc2_;
         }
      }
      
      public function getLayer(param1:int) : ALayer
      {
         return this.am.getALayer(param1);
      }
      
      private function tickObject(param1:int) : void
      {
         var _loc2_:MapObjectRender = null;
         var _loc3_:int = 0;
         if(this.tickableObjectRenders != null)
         {
            for each(_loc2_ in this.tickableObjectRenders)
            {
               _loc2_.tick(param1);
            }
         }
         else
         {
            this.tickableObjectRenders = [];
            _loc3_ = 0;
            while(_loc3_ < this.objectRenders.length)
            {
               _loc2_ = this.objectRenders[_loc3_];
               if(_loc2_.tickable)
               {
                  _loc2_.tick(param1);
                  this.tickableObjectRenders.push(_loc2_);
               }
               _loc3_++;
            }
         }
      }
      
      protected function draw() : void
      {
         this.drawGroup();
         this.drawBack();
         this.drawPortal();
         this.bringToFront(this._frontBackGroups);
      }
      
      protected function drawBack() : void
      {
         var _loc2_:Back = null;
         var _loc1_:Object = this.data.backs;
         for each(_loc2_ in _loc1_)
         {
            if(_loc2_.bS != "")
            {
               this.addBack(_loc2_);
            }
         }
      }
      
      public function clear() : void
      {
         this.am.clear();
         DisplayUtil.removeAllChildren(this.smallMapContainer);
         DisplayUtil.removeAllChildren(this.backContainer);
         DisplayUtil.removeAllChildren(this.frontContainer);
         this.backContainer.alpha = 1;
         this._backGroups = [];
         this._moveBackGroups = [];
         this._frontBackGroups = [];
         this.portalRenders = [];
         this.addedPortals = [];
         this.objectRenders = [];
         this.tipRenders = {};
         this.tickableObjectRenders = null;
      }
      
      public function get scrollRect() : Rectangle
      {
         return this._scrollRect;
      }
      
      public function set data(param1:MapData) : void
      {
         this._data = param1;
         this.startCameraX = this._data.backs[0].x + Config.STAGE_WIDTH / 2;
         this.startCameraY = this._data.backs[0].y + Config.STAGE_HEIGHT;
         this.draw();
      }
      
      protected function drawPortal() : void
      {
         var _loc2_:PortalRender = null;
         var _loc3_:Portal = null;
         var _loc4_:int = 0;
         var _loc1_:Array = this.portals;
         _loc4_ = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc3_ = _loc1_[_loc4_];
            _loc2_ = new PortalRender(_loc3_,_loc4_);
            _loc2_.x = _loc3_.x;
            _loc2_.y = _loc3_.y;
            this.getLayer(7).addChild(_loc2_);
            this.portalRenders[_loc4_] = _loc2_;
            _loc4_++;
         }
      }
      
      protected function addTomove(param1:MapBackGroup) : void
      {
         this._moveBackGroups.push(param1);
      }
      
      public function addPortal(param1:Portal) : void
      {
         if(!this._data)
         {
            return;
         }
         this.addedPortals.push(param1);
         var _loc2_:int = int(this.portalRenders.length);
         var _loc3_:PortalRender = new PortalRender(param1,_loc2_);
         this.portalRenders[_loc2_] = _loc3_;
         _loc3_.x = param1.x;
         _loc3_.y = param1.y;
         this.getLayer(7).addChild(_loc3_);
      }
      
      private function tickTile(param1:int) : void
      {
      }
      
      private function tickPortal(param1:int) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < this.portalRenders.length)
         {
            this.portalRenders[_loc2_].tick(param1);
            _loc2_++;
         }
      }
      
      public function removeSmallMap() : void
      {
         if(this.smallMapContainer.numChildren > 0)
         {
            DisplayUtil.removeAllChildren(this.smallMapContainer);
            TweenLite.to(this.backContainer,0.5,{"alpha":1});
         }
      }
      
      protected function bringToFront(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            this._container.setChildIndex(param1[_loc2_],this._container.numChildren - 1);
            _loc2_++;
         }
      }
   }
}

