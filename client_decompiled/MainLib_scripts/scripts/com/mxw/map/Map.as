package com.mxw.map
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.StringTool;
   import com.mxw.map.data.MapData;
   import com.mxw.map.data.Portal;
   import com.mxw.map.renders.MapRender;
   import com.mxw.map.renders.PhysicRender;
   import com.mxw.map.renders.PortalRender;
   import com.mxw.roles.controllers.JinChuFuBenRolesSpeedManager;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class Map extends MovieClip implements IMap
   {
      
      public var physicLayer:PhysicRender;
      
      public var nearLayer:MovieClip;
      
      private var _viewRect:Rectangle;
      
      public var rolesLayer:MovieClip;
      
      protected var _data:MapData;
      
      private var _notFindMaps:Array;
      
      public var mapRender:MapRender;
      
      public var allLayers:Array;
      
      public var isDebug:Boolean = false;
      
      public var effectsLayer:MovieClip;
      
      public var overheadLayer:MovieClip;
      
      public function Map()
      {
         super();
         this.create();
      }
      
      public static function getInstance() : Map
      {
         return InstanceManager.createSingletonInstance(Map);
      }
      
      public static function lpad(param1:int, param2:int, param3:String = "0") : String
      {
         var _loc4_:String = String(param1);
         var _loc5_:int = _loc4_.length;
         if(_loc5_ < param2)
         {
            _loc4_ = new Array(param2 - _loc5_ + 1).join(param3) + _loc4_;
         }
         return _loc4_;
      }
      
      public function get portals() : Array
      {
         return this.mapRender.portals;
      }
      
      public function onUpdatePortalStat(param1:int, param2:int, param3:Boolean, param4:String) : void
      {
         var _loc5_:PortalRender = null;
         if(this.data.id == param1)
         {
            _loc5_ = this.getPortalRender(param2);
            if(_loc5_)
            {
               if(!param3)
               {
                  _loc5_.msgUnable = param4;
               }
               _loc5_.portalEnabled = param3;
            }
         }
      }
      
      public function get nowInKuaFu() : Boolean
      {
         return this._data.id == 100020000;
      }
      
      public function removePortal(param1:int) : void
      {
         this.mapRender.removePortal(param1);
      }
      
      public function get nowInKaoShi() : Boolean
      {
         return this._data.id == 504000000 || this._data.id == 505000000;
      }
      
      public function tick(param1:int) : void
      {
         this.mapRender.tick(param1);
      }
      
      public function getPortalRender(param1:int) : PortalRender
      {
         var _loc3_:PortalRender = null;
         var _loc2_:Array = this.mapRender.portalRenders;
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_.data.id == param1)
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      public function get worldMapId() : int
      {
         var _loc1_:String = lpad(this.mapid,9);
         if(_loc1_.charAt(0) != "1")
         {
            return 0;
         }
         var _loc2_:int = int(parseInt(_loc1_.substr(0,3)));
         var _loc3_:int = int(parseInt(_loc1_.charAt(4)));
         if(_loc3_ != 0)
         {
            if(_loc2_ == 100)
            {
               _loc3_ = 0;
            }
            else
            {
               _loc3_ = 1;
            }
         }
         _loc1_ = _loc1_.substr(0,4) + _loc3_ + _loc1_.substr(5,4);
         return parseInt(_loc1_);
      }
      
      public function get nowInNotFindPathMap() : Boolean
      {
         if(!this._notFindMaps)
         {
            this._notFindMaps = StringTool.getNoPathFindMaps();
         }
         if(Boolean(this._notFindMaps) && this._notFindMaps.indexOf(this._data.id) != -1)
         {
            return true;
         }
         return false;
      }
      
      public function get viewRect() : Rectangle
      {
         return this._viewRect;
      }
      
      public function get nowInCopy() : Boolean
      {
         var _loc1_:int = this._data.id / 100000000;
         return _loc1_ == 4;
      }
      
      public function get data() : MapData
      {
         return this._data;
      }
      
      override public function set scrollRect(param1:Rectangle) : void
      {
         super.scrollRect = param1;
         this.mapRender.scrollRect = param1;
      }
      
      public function get nowInMuVsXiao() : Boolean
      {
         if(!this._data)
         {
            return false;
         }
         return this._data.id == 502000000;
      }
      
      public function get rightUsefulX() : Number
      {
         return this.data.rightUsefulY;
      }
      
      public function setMiniMap(param1:int) : void
      {
         this.mapRender.addSmallMap(param1);
      }
      
      public function clear() : void
      {
         this.mapRender.clear();
      }
      
      public function set data(param1:MapData) : void
      {
         this._data = param1;
         if(this._data.info.VRLeft != int.MIN_VALUE)
         {
            this._viewRect.left = this._data.info.VRLeft;
            this._viewRect.right = this._data.info.VRRight;
            this._viewRect.top = this._data.info.VRTop;
            this._viewRect.bottom = this._data.info.VRBottom;
         }
         else
         {
            this._viewRect.left = int.MIN_VALUE;
            this._viewRect.right = int.MIN_VALUE;
            this._viewRect.top = int.MIN_VALUE;
            this._viewRect.bottom = int.MIN_VALUE;
            this._viewRect.left = this._data.minX;
            this._viewRect.right = this._data.maxX;
         }
         this.physicLayer.data = this._data;
         if(!this.isDebug)
         {
            this.mapRender.data = this._data;
         }
         this.physicLayer.visible = this.isDebug;
         if(this.nowInNotFindPathMap)
         {
            JinChuFuBenRolesSpeedManager.getInstance().loadSpeedConfig();
         }
      }
      
      public function get nowInZhanChang() : Boolean
      {
         var _loc1_:int = this._data.id / 100000000;
         var _loc2_:Boolean = _loc1_ == 5;
         if(this._data.id == 507000000)
         {
            return false;
         }
         return _loc2_;
      }
      
      public function get nowJinChuFuBen() : Boolean
      {
         return this._data.id == 406010000;
      }
      
      public function addPortal(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Point) : void
      {
         if(this.data.id != param4)
         {
            return;
         }
         var _loc7_:Portal = new Portal();
         _loc7_.pn = "";
         _loc7_.tn = "";
         _loc7_.oid = param2;
         _loc7_.x = param6.x;
         _loc7_.y = param6.y;
         _loc7_.id = param3;
         _loc7_.pt = param1;
         _loc7_.tm = param5;
         this.mapRender.addPortal(_loc7_);
      }
      
      public function get nowInJingji() : Boolean
      {
         return this._data.id == 503000000;
      }
      
      public function get nowIn3v3() : Boolean
      {
         return this._data.id == 100030000;
      }
      
      public function get nowInNinja3v3() : Boolean
      {
         return this._data.id == 100030001;
      }
      
      public function get mapid() : int
      {
         return this._data.id;
      }
      
      public function removeSmallMap() : void
      {
         this.mapRender.removeSmallMap();
      }
      
      public function get leftUsefulX() : Number
      {
         return this.data.leftUsefulX;
      }
      
      protected function create() : void
      {
         var _loc1_:MovieClip = null;
         this._viewRect = new Rectangle();
         this.nearLayer = new MovieClip();
         this.rolesLayer = new MovieClip();
         this.overheadLayer = new MovieClip();
         this.overheadLayer.mouseEnabled = false;
         this.physicLayer = new PhysicRender();
         this.physicLayer.mouseEnabled = false;
         this.effectsLayer = new MovieClip();
         this.effectsLayer.mouseEnabled = false;
         this.allLayers = [this.nearLayer,this.rolesLayer,this.overheadLayer,this.physicLayer,this.effectsLayer];
         for each(_loc1_ in this.allLayers)
         {
            addChild(_loc1_);
         }
         this.mapRender = new MapRender();
         this.mapRender.container = this.nearLayer;
      }
   }
}

