package com.mxw.uifl.controls.worldMap
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.display.MCAsyn;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.smallMap.SmallMapHelper;
   import com.mxw.uifl.controls.smallMap.SmallMapTooltip;
   import fl.controls.List;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFieldType;
   import flash.utils.Dictionary;
   
   public class WorldMap2 extends UIWindow
   {
      
      private static var _worldMap:WorldMap2;
      
      public static var isShowHelp:Boolean = false;
      
      public static var PANNEL_IS_CLOSE:Boolean = false;
      
      public var portContainer:Sprite;
      
      private var curMapElementContainer:Sprite;
      
      private var _x:int = 5;
      
      private var falgArr:Array;
      
      private var frontObj:Object;
      
      private var curSelectMc:Sprite;
      
      private var leftElementBg:Sprite;
      
      private var _mapObj:Object;
      
      private var MCAsyn_WorldMap_front:MCAsyn;
      
      private var worldMapContainer:Sprite;
      
      private var _curSpeed:int = 1;
      
      private var _y:int = 5;
      
      private var worldMapBg:Sprite;
      
      private var MCAsyn_WorldMap_Back:MCAsyn;
      
      private var textInputX:TextField;
      
      private var textInputY:TextField;
      
      private var background_1:Sprite;
      
      private var _mapContainer:Sprite;
      
      private var curSelectBtn:MButton3;
      
      private var _crtOverHelper:SmallMapHelper;
      
      private var anchorMovieClip:FrameQueueAnimation;
      
      private var qianwangBtn:MButton3;
      
      private var _mapPanel:Sprite;
      
      private var frontMovieClip:MovieClip;
      
      private var backMovieClip:MovieClip;
      
      private var _curBlue:int = 6;
      
      private var _list:List;
      
      private var backObj:Object;
      
      private var worldMapBtn:MButton3;
      
      private var searchBtn:MButton3;
      
      public var isAnchorFalg:Boolean = true;
      
      private var mapScaleBiLi:int;
      
      public var npcContainer:Sprite;
      
      private var worldMapMcArr:Array;
      
      private var rightElementBg:Sprite;
      
      private var curMapTitle:TextField;
      
      private var dicNpcIdToTip:Dictionary = new Dictionary();
      
      private var _tooltip:SmallMapTooltip = null;
      
      private var curMapBtn:MButton3;
      
      public var charContainer:Sprite;
      
      private var mapTrueHeight:int;
      
      private var mapTrueWidth:int;
      
      private var curMapContainer:Sprite;
      
      private var worldMapObjArr:Array;
      
      public var playerHelper:SmallMapHelper;
      
      public function WorldMap2()
      {
         super(769,492);
         this.init();
      }
      
      public static function getInstance() : WorldMap2
      {
         if(_worldMap == null)
         {
            _worldMap = new WorldMap2();
         }
         return _worldMap;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(Boolean(this._tooltip) && Boolean(this._tooltip.parent))
         {
            this._tooltip.parent.removeChild(this._tooltip);
         }
         super.onCloseBtnClick(null);
         if(this.anchorMovieClip)
         {
            API.customHander.removeTick(this.anchorMovieClip);
            this.anchorMovieClip = null;
            if(this.MCAsyn_WorldMap_Back)
            {
               if(this.MCAsyn_WorldMap_Back.hasEventListener(Event.COMPLETE))
               {
                  this.MCAsyn_WorldMap_Back.removeEventListener(Event.COMPLETE,this.oncompleteBack);
               }
               this.MCAsyn_WorldMap_Back = null;
            }
            if(this.MCAsyn_WorldMap_front)
            {
               if(this.MCAsyn_WorldMap_front.hasEventListener(Event.COMPLETE))
               {
                  this.MCAsyn_WorldMap_front.removeEventListener(Event.COMPLETE,this.oncompleteFront);
               }
               this.MCAsyn_WorldMap_front = null;
            }
         }
      }
      
      public function destroy() : void
      {
         if(API.ui.content.remitMapWindow)
         {
            API.ui.content.setRemitMapWindowVisible();
         }
      }
      
      private function mapLoadCompleteHandler() : void
      {
         this.mapTrueWidth = this._mapPanel.width;
         this.mapTrueHeight = this._mapPanel.height;
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Sprite = null;
         var _loc4_:TextField = null;
         var _loc5_:TextField = null;
         var _loc7_:Sprite = null;
         title = CN.WORLD_MAP_TITLE;
         this.worldMapMcArr = [];
         this.worldMapObjArr = [];
         this.falgArr = [];
         this.background_1 = new MYellow_background();
         this.background_1.x = 6;
         this.background_1.y = 33;
         this.background_1.width = background.width - 12;
         this.background_1.height = 453;
         addChild(this.background_1);
         this.curMapContainer = new Sprite();
         this.curMapContainer.x = 12;
         this.curMapContainer.y = 57;
         addChild(this.curMapContainer);
         this.curMapTitle = new TextField();
         this.curMapTitle.x = 0;
         this.curMapTitle.y = -20;
         this.curMapTitle.width = this.background_1.width;
         this.curMapTitle.autoSize = TextFieldAutoSize.CENTER;
         this.curMapTitle.mouseEnabled = false;
         this.curMapTitle.selectable = false;
         this.curMapTitle.htmlText = "<font color=\"#ffffff\"></font>";
         this.curMapContainer.addChild(this.curMapTitle);
         this.leftElementBg = new MPane_background();
         this.leftElementBg.x = 0;
         this.leftElementBg.y = 0;
         this.leftElementBg.width = 538;
         this.leftElementBg.height = 422;
         this.curMapContainer.addChild(this.leftElementBg);
         _loc1_ = new UISwfMovieClipAgent("UISwf_Cloud_background",true).mcIgnoreLoading;
         _loc1_.x = 0;
         _loc1_.y = 0;
         _loc1_.alpha = 0.25;
         this.curMapContainer.addChild(_loc1_);
         this.rightElementBg = new MPane_background();
         this.rightElementBg.x = this.leftElementBg.x + this.leftElementBg.width;
         this.rightElementBg.y = 0;
         this.rightElementBg.width = 207;
         this.rightElementBg.height = 422;
         this.curMapContainer.addChild(this.rightElementBg);
         this.curMapElementContainer = new Sprite();
         this.curMapElementContainer.x = 0;
         this.curMapElementContainer.y = 0;
         this.curMapContainer.addChild(this.curMapElementContainer);
         _loc2_ = new MTextInput_background();
         _loc2_.x = this.rightElementBg.x + 23;
         _loc2_.y = 7;
         _loc2_.width = 50;
         _loc2_.height = 20;
         this.curMapContainer.addChild(_loc2_);
         var _loc3_:Sprite = new MTextInput_background();
         _loc3_.x = this.rightElementBg.x + 100;
         _loc3_.y = 7;
         _loc3_.width = 50;
         _loc3_.height = 20;
         this.curMapContainer.addChild(_loc3_);
         _loc4_ = new TextField();
         _loc4_.x = this.rightElementBg.x + 5;
         _loc4_.y = 8;
         _loc4_.text = "X：";
         this.curMapContainer.addChild(_loc4_);
         _loc5_ = new TextField();
         _loc5_.x = this.rightElementBg.x + 82;
         _loc5_.y = 8;
         _loc5_.text = "Y：";
         this.curMapContainer.addChild(_loc5_);
         _loc4_.textColor = _loc5_.textColor = UIConfig.UI_ORANGE;
         _loc4_.filters = _loc5_.filters = BaseUtil.getGlowFilter();
         _loc4_.mouseEnabled = _loc5_.mouseEnabled = false;
         _loc4_.selectable = _loc5_.selectable = false;
         this.textInputX = new TextField();
         this.textInputX.x = _loc2_.x;
         this.textInputX.y = _loc2_.y;
         this.textInputX.textColor = 16777215;
         this.textInputX.width = _loc2_.width;
         this.textInputX.height = _loc2_.height;
         this.textInputX.type = TextFieldType.INPUT;
         this.textInputX.restrict = "0123456789";
         this.textInputX.selectable = true;
         this.textInputX.autoSize = TextFieldAutoSize.CENTER;
         this.curMapContainer.addChild(this.textInputX);
         this.textInputY = new TextField();
         this.textInputY.x = _loc3_.x;
         this.textInputY.y = _loc3_.y;
         this.textInputY.textColor = 16777215;
         this.textInputY.width = _loc3_.width;
         this.textInputY.height = _loc3_.height;
         this.textInputY.type = TextFieldType.INPUT;
         this.textInputY.restrict = "0123456789";
         this.textInputY.autoSize = TextFieldAutoSize.CENTER;
         this.curMapContainer.addChild(this.textInputY);
         var _loc6_:Sprite = new LineHPicF();
         _loc6_.x = this.rightElementBg.x;
         _loc6_.y = _loc2_.y + _loc2_.height + 5;
         _loc6_.width = this.rightElementBg.width;
         this.curMapContainer.addChild(_loc6_);
         _loc7_ = new LineHPicF();
         _loc7_.x = this.rightElementBg.x;
         _loc7_.y = 390;
         _loc7_.width = this.rightElementBg.width;
         this.curMapContainer.addChild(_loc7_);
         this.curMapBtn = new MTabButtonF();
         this.curMapBtn.x = 18;
         this.curMapBtn.y = 39;
         this.curMapBtn.isScale9Grid = false;
         this.curMapBtn.width = UIConfig.btn_width_four;
         this.curMapBtn.text = CN.WORLD_MAP_CURRENT_MAP;
         this.curMapBtn.addEventListener(MouseEvent.CLICK,this.onClickTabBtn);
         addChild(this.curMapBtn);
         this.worldMapBtn = new MTabButtonF();
         this.worldMapBtn.x = this.curMapBtn.x + this.curMapBtn.width + 1;
         this.worldMapBtn.y = 39;
         this.worldMapBtn.isScale9Grid = false;
         this.worldMapBtn.width = UIConfig.btn_width_four;
         this.worldMapBtn.text = CN.WORLD_MAP_WORLD_MAP;
         this.worldMapBtn.addEventListener(MouseEvent.CLICK,this.onClickTabBtn);
         addChild(this.worldMapBtn);
         this.curSelectBtn = this.curMapBtn;
         this.curSelectBtn.enabled = false;
         this.qianwangBtn = new MButtonF();
         this.qianwangBtn.x = _loc3_.x + _loc3_.width + 12;
         this.qianwangBtn.y = _loc3_.y;
         this.qianwangBtn.text = CN.WORLD_MAP_QIANWANG;
         this.qianwangBtn.width = UIConfig.btn_width_two;
         this.qianwangBtn.isScale9Grid = false;
         this.qianwangBtn.addEventListener(MouseEvent.CLICK,this.onClickQianwangBtn);
         this.curMapContainer.addChild(this.qianwangBtn);
         this.searchBtn = new MButtonF();
         this.searchBtn.x = this.rightElementBg.x + 60;
         this.searchBtn.y = 395;
         this.searchBtn.text = CN.WORLD_MAP_SEARCH;
         this.searchBtn.width = UIConfig.btn_width_six;
         this.searchBtn.isScale9Grid = false;
         this.searchBtn.addEventListener(MouseEvent.CLICK,this.onClickMoveBtn);
         this.curMapContainer.addChild(this.searchBtn);
         this._list = new List();
         this._list.width = this.rightElementBg.width - 10;
         this._list.height = 340;
         this._list.x = this.rightElementBg.x + 5;
         this._list.y = _loc6_.y + 5;
         this.curMapContainer.addChild(this._list);
         this._list.setStyle("cellRenderer",FonundRoadWorldMapCell);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onListHand);
         this._list.doubleClickEnabled = true;
         this._list.addEventListener(ListEvent.ITEM_DOUBLE_CLICK,this.onDoubleHand);
         this.drawCurrentMap();
      }
      
      private function updateMapView() : void
      {
         if(!this._mapPanel.hasEventListener(MouseEvent.CLICK))
         {
            this._mapPanel.addEventListener(MouseEvent.CLICK,this.onClickMapToFindPath);
         }
         this._mapPanel.x = this.leftElementBg.width / 2 - this.mapTrueWidth / 2;
         this._mapPanel.y = this.leftElementBg.height / 2 - this.mapTrueHeight / 2;
      }
      
      private function onClickOutMc(param1:MouseEvent) : void
      {
         this.curSelectMc.filters = null;
         removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
      }
      
      private function onDoubleHand(param1:ListEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(this._list.selectedItem.id)
            {
               API.characterHandler.MovePlayerToNpc(this._list.selectedItem.id);
            }
            else
            {
               API.player.pathFind(int(this._list.selectedItem.x),int(this._list.selectedItem.y));
            }
         }
      }
      
      private function oncompleteBack(param1:Event) : void
      {
         var _loc2_:int = 0;
         if(Boolean(this.MCAsyn_WorldMap_Back) && this.MCAsyn_WorldMap_Back.ready)
         {
            BaseLoading.hideLoading(this.worldMapBg);
            this.backMovieClip = this.MCAsyn_WorldMap_Back.data;
            this.backMovieClip.x = this._x;
            this.backMovieClip.y = this._y;
            _loc2_ = this.worldMapContainer.getChildIndex(this.worldMapBg);
            this.worldMapContainer.addChildAt(this.backMovieClip,_loc2_ + 1);
         }
      }
      
      override public function initWindow() : void
      {
         this.setMap(API.ui.content.smallMapWindow._mapObj,API.ui.content.smallMapWindow._doors);
         this.setNpcStatus(API.ui.content.smallMapWindow._id,API.ui.content.smallMapWindow._status,API.ui.content.smallMapWindow._funcType);
         var _loc1_:Array = API.ui.content.smallMapWindow._npcValue_arr;
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.addNpc(_loc1_[_loc3_]);
            _loc3_++;
         }
         this.setPlayerPosition(API.player.x,API.player.y);
      }
      
      private function onMoveWhileTip(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(Boolean(this._tooltip) && Boolean(stage))
         {
            this._tooltip.x = stage.mouseX + 8;
            this._tooltip.y = stage.mouseY + 12;
            _loc2_ = Config.STAGE_WIDTH - this._tooltip.width;
            _loc3_ = Config.STAGE_HEIGHT - this._tooltip.height;
            this._tooltip.x = this._tooltip.x > _loc2_ ? _loc2_ : this._tooltip.x;
            this._tooltip.y = this._tooltip.y > _loc3_ ? _loc3_ : this._tooltip.y;
         }
      }
      
      private function onListHand(param1:ListEvent) : void
      {
      }
      
      public function anchorPiont() : void
      {
         var _loc1_:int = 0;
         if(this.anchorMovieClip)
         {
            this.anchorMovieClip.visible = API.map.worldMapId == 0 ? false : true;
            if(API.map.worldMapId == 0)
            {
               API.customHander.removeTick(this.anchorMovieClip);
            }
            else
            {
               API.customHander.addTick(this.anchorMovieClip);
            }
            _loc1_ = 0;
            while(_loc1_ < this.worldMapObjArr.length)
            {
               if(this.worldMapObjArr[_loc1_].mapid == API.map.worldMapId)
               {
                  this.anchorMovieClip.x = this.worldMapMcArr[_loc1_].x + this.worldMapMcArr[_loc1_].width / 2;
                  this.anchorMovieClip.y = this.worldMapMcArr[_loc1_].y + this.worldMapMcArr[_loc1_].height / 2;
               }
               _loc1_++;
            }
         }
      }
      
      public function removeMap() : void
      {
         this.curMapTitle.htmlText = "";
         while(this._mapContainer.numChildren > 0)
         {
            this._mapContainer.removeChildAt(0);
         }
         this._crtOverHelper = null;
      }
      
      private function mouseOverHelper(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(null == this._tooltip)
         {
            this._tooltip = new SmallMapTooltip(16777215,12,2104381);
         }
         var _loc2_:SmallMapHelper = param1.currentTarget as SmallMapHelper;
         this._crtOverHelper = _loc2_;
         this._tooltip.text = _loc2_.helperName;
         if(stage)
         {
            this._tooltip.x = stage.mouseX + 8;
            this._tooltip.y = stage.mouseY + 12;
            _loc3_ = Config.STAGE_WIDTH - this._tooltip.width;
            _loc4_ = Config.STAGE_HEIGHT - this._tooltip.height;
            this._tooltip.x = this._tooltip.x > _loc3_ ? _loc3_ : this._tooltip.x;
            this._tooltip.y = this._tooltip.y > _loc4_ ? _loc4_ : this._tooltip.y;
            stage.addChild(this._tooltip);
            stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
         }
      }
      
      public function setData() : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc1_:int = int(API.map.mapid);
         var _loc2_:Array = StringTool.getPortalsFromMapid(_loc1_);
         var _loc3_:Array = StringTool.getNPCListFromMapid(_loc1_);
         var _loc4_:DataProvider = new DataProvider();
         if(_loc3_)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_.length)
            {
               _loc4_.addItem(_loc3_[_loc5_]);
               _loc5_++;
            }
         }
         if(_loc2_)
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_.length)
            {
               _loc4_.addItem(_loc2_[_loc6_]);
               _loc6_++;
            }
         }
         this._list.dataProvider = _loc4_;
         this.textInputX.text = "";
         this.textInputY.text = "";
      }
      
      public function removeAllPortal() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.portContainer.numChildren > 0)
         {
            _loc1_ = this.portContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.portContainer.removeChildAt(0);
         }
      }
      
      public function removeAllNpc() : void
      {
         var _loc1_:SmallMapHelper = null;
         while(this.npcContainer.numChildren > 0)
         {
            _loc1_ = this.npcContainer.getChildAt(0) as SmallMapHelper;
            this.removeMouseListener(_loc1_);
            this.npcContainer.removeChildAt(0);
         }
         this.dicNpcIdToTip = new Dictionary();
      }
      
      private function removeMouseListener(param1:SmallMapHelper) : void
      {
         if(Boolean(param1) && param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.removeEventListener(MouseEvent.MOUSE_OVER,this.mouseOverHelper);
            param1.removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHelper);
            this.removeOneHelper(param1);
         }
      }
      
      private function addMouseListener(param1:SmallMapHelper) : void
      {
         if(Boolean(param1) && !param1.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            param1.addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverHelper);
            param1.addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutHelper);
         }
      }
      
      private function onClickMapToFindPath(param1:MouseEvent) : void
      {
         API.characterHandler.pathFind(this._mapPanel.mouseX * this.mapScaleBiLi - this._mapObj.centerX,this._mapPanel.mouseY * this.mapScaleBiLi - this._mapObj.centerY,0,true);
      }
      
      private function onClickMc(param1:MouseEvent) : void
      {
         var _loc2_:int = this.worldMapMcArr.indexOf(param1.target);
         API.characterHandler.MovePlayerWorldMap(this.worldMapObjArr[_loc2_]);
      }
      
      public function setPlayerPosition(param1:Number, param2:Number) : void
      {
         this.setMcPosition(this.playerHelper,param1,param2);
      }
      
      private function mouseOutHelper(param1:MouseEvent) : void
      {
         this._crtOverHelper = null;
         if(Boolean(stage) && Boolean(this._tooltip))
         {
            stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
            if(stage.contains(this._tooltip))
            {
               stage.removeChild(this._tooltip);
            }
         }
      }
      
      private function initWorldMapBg() : void
      {
         this.worldMapContainer = new Sprite();
         this.worldMapContainer.x = 12;
         this.worldMapContainer.y = 57;
         this.worldMapContainer.visible = false;
         addChild(this.worldMapContainer);
         var _loc1_:TextField = new TextField();
         _loc1_.x = 0;
         _loc1_.y = -20;
         _loc1_.width = this.background_1.width;
         _loc1_.autoSize = TextFieldAutoSize.CENTER;
         _loc1_.mouseEnabled = false;
         _loc1_.selectable = false;
         _loc1_.htmlText = CN.WORLD_MAP_SAY;
         this.worldMapContainer.addChild(_loc1_);
         this.worldMapBg = new MPane_background();
         this.worldMapBg.x = 0;
         this.worldMapBg.y = 0;
         this.worldMapBg.width = 745;
         this.worldMapBg.height = 422;
         this.worldMapContainer.addChild(this.worldMapBg);
      }
      
      private function drawCurrentMap() : void
      {
         this._mapPanel = new Sprite();
         this.curMapContainer.addChild(this._mapPanel);
         this.portContainer = new Sprite();
         this.npcContainer = new Sprite();
         this._mapContainer = new Sprite();
         this.charContainer = new Sprite();
         this._mapPanel.addChild(this._mapContainer);
         this._mapPanel.addChild(this.npcContainer);
         this._mapPanel.addChild(this.portContainer);
         this._mapPanel.addChild(this.charContainer);
         this.playerHelper = SmallMapHelper.getCharMC();
         this.charContainer.addChild(this.playerHelper);
      }
      
      public function addNpc(param1:Object) : void
      {
         var _loc2_:SmallMapHelper = null;
         if(!this.dicNpcIdToTip[param1.id])
         {
            _loc2_ = SmallMapHelper.getNPCMC(param1.name,0,param1.funcType);
            this.dicNpcIdToTip[param1.id] = _loc2_;
            this.npcContainer.addChild(_loc2_);
            this.setMcPosition(_loc2_,param1.x,param1.y);
            this.addMouseListener(_loc2_);
         }
      }
      
      private function removeOneHelper(param1:SmallMapHelper) : void
      {
         if(param1 == this._crtOverHelper)
         {
            if(Boolean(stage) && Boolean(this._tooltip))
            {
               stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMoveWhileTip);
               if(stage.contains(this._tooltip))
               {
                  stage.removeChild(this._tooltip);
               }
            }
            this._crtOverHelper = null;
         }
      }
      
      public function setMap(param1:Object, param2:Array = null) : void
      {
         var _loc3_:ByteArrayImage = null;
         var _loc4_:Object = null;
         if(param1 != null)
         {
            this._mapObj = param1;
            this.curMapTitle.htmlText = CN.replaceString(CN.WORLD_MAP_CURRENT_MAP_NAME,param1.name);
            _loc3_ = (param1.image as ByteArrayImage).clone();
            this._mapContainer.addChild(_loc3_);
            this.mapLoadCompleteHandler();
            this.mapScaleBiLi = param1.scale;
            while(param1.width / this.mapScaleBiLi > this.leftElementBg.width - 10)
            {
               ++this.mapScaleBiLi;
               if(this.mapScaleBiLi > 20)
               {
                  break;
               }
            }
            while(param1.height / this.mapScaleBiLi > this.leftElementBg.height - 10)
            {
               ++this.mapScaleBiLi;
               if(this.mapScaleBiLi > 20)
               {
                  break;
               }
            }
            _loc3_.scaleX = _loc3_.scaleY = param1.scale * 1 / this.mapScaleBiLi;
            this.mapTrueWidth = param1.width / this.mapScaleBiLi;
            this.mapTrueHeight = param1.height / this.mapScaleBiLi;
            this.updateMapView();
            if(Boolean(param2) && param2.length > 0)
            {
               for each(_loc4_ in param2)
               {
                  this.adddoor(_loc4_);
               }
            }
         }
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         this.curSelectMc.filters = [new GlowFilter(16777215,1,this._curBlue,this._curBlue)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 20)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      private function onClickMoveBtn(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            if(this._list.selectedItem.id)
            {
               API.characterHandler.MovePlayerToNpc(this._list.selectedItem.id);
            }
            else
            {
               API.player.pathFind(int(this._list.selectedItem.x),int(this._list.selectedItem.y));
            }
         }
         else
         {
            API.ui.addNotice(CN.NPC_SEACTH);
         }
      }
      
      public function updateTabBtn() : void
      {
         if(this.curSelectBtn)
         {
            this.curSelectBtn.enabled = true;
         }
         this.curSelectBtn = this.curMapBtn;
         this.curSelectBtn.enabled = false;
         this.curMapContainer.visible = true;
         if(this.worldMapContainer)
         {
            this.worldMapContainer.visible = false;
         }
      }
      
      public function removeNPC(param1:int) : void
      {
         if(!this.dicNpcIdToTip[param1])
         {
            return;
         }
         var _loc2_:SmallMapHelper = this.dicNpcIdToTip[param1] as SmallMapHelper;
         delete this.dicNpcIdToTip[param1];
         if(this.npcContainer.contains(_loc2_))
         {
            this.npcContainer.removeChild(_loc2_);
         }
         this.removeMouseListener(_loc2_);
      }
      
      private function onClickTabBtn(param1:MouseEvent) : void
      {
         if(this.curSelectBtn)
         {
            this.curSelectBtn.enabled = true;
         }
         this.curSelectBtn = param1.target as MButton3;
         this.curSelectBtn.enabled = false;
         if(param1.target == this.curMapBtn)
         {
            this.curMapContainer.visible = true;
            this.worldMapContainer.visible = false;
         }
         else if(param1.target == this.worldMapBtn)
         {
            if(!this.worldMapContainer)
            {
               this.drawWorldMap();
            }
            this.worldMapContainer.visible = true;
            this.curMapContainer.visible = false;
         }
      }
      
      private function onClickQianwangBtn(param1:MouseEvent) : void
      {
         var _loc2_:int = int(this.textInputX.text);
         var _loc3_:int = int(this.textInputY.text);
         _loc2_ *= 100;
         _loc3_ *= 100;
         API.characterHandler.pathFind(_loc2_,_loc3_,0,true);
      }
      
      private function onClickOverMc(param1:MouseEvent) : void
      {
         this.curSelectMc = param1.target as MovieClip;
         addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
      }
      
      public function drawWorldMap() : void
      {
         var _loc8_:int = 0;
         this.initWorldMapBg();
         var _loc1_:Object = ImgUtil.getImg(ImgType.UIBmp,"WorldMap");
         var _loc2_:Object = ObjectAccessor.getFromObject(_loc1_,"arrow");
         this.anchorMovieClip = new FrameQueueAnimation();
         this.anchorMovieClip.data = _loc2_;
         this.anchorMovieClip.mouseEnabled = this.anchorMovieClip.mouseChildren = false;
         API.customHander.addTick(this.anchorMovieClip);
         BaseLoading.showLoading(this.worldMapBg,this.worldMapBg.width,this.worldMapBg.height,new Point(0,0));
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"WorldMap");
         this.backObj = ObjectAccessor.getFromObject(_loc3_,"back");
         var _loc4_:String = ObjectAccessor.getFromObject(this.backObj,["info","className"]);
         var _loc5_:String = ObjectAccessor.getFromObject(this.backObj,["info","swfName"]);
         this.MCAsyn_WorldMap_Back = new MCAsyn(_loc5_,_loc4_);
         if(this.MCAsyn_WorldMap_Back.ready)
         {
            BaseLoading.hideLoading(this.worldMapBg);
            this.backMovieClip = this.MCAsyn_WorldMap_Back.data;
            this.backMovieClip.x = this._x;
            this.backMovieClip.y = this._y;
            _loc8_ = this.worldMapContainer.getChildIndex(this.worldMapBg);
            this.worldMapContainer.addChildAt(this.backMovieClip,_loc8_ + 1);
         }
         else
         {
            this.MCAsyn_WorldMap_Back.addEventListener(Event.COMPLETE,this.oncompleteBack);
         }
         this.frontObj = ObjectAccessor.getFromObject(_loc3_,"front");
         var _loc6_:String = ObjectAccessor.getFromObject(this.frontObj,["info","className"]);
         var _loc7_:String = ObjectAccessor.getFromObject(this.frontObj,["info","swfName"]);
         this.MCAsyn_WorldMap_front = new MCAsyn(_loc7_,_loc6_);
         if(this.MCAsyn_WorldMap_front.ready)
         {
            this.frontMovieClip = this.MCAsyn_WorldMap_front.data;
            this.frontMovieClip.x = this._x;
            this.frontMovieClip.y = this._y;
            this.worldMapContainer.addChild(this.frontMovieClip);
            this.getWorldMapChildMc();
         }
         else
         {
            this.MCAsyn_WorldMap_front.addEventListener(Event.COMPLETE,this.oncompleteFront);
         }
      }
      
      private function getWorldMapChildMc() : void
      {
         if(this.anchorMovieClip)
         {
            this.frontMovieClip.addChild(this.anchorMovieClip);
         }
         var _loc1_:String = "worldMapItem_";
         var _loc2_:String = "bangqi_";
         var _loc3_:int = 1;
         while(_loc3_ < 1000)
         {
            if(!this.frontObj.hasOwnProperty(_loc3_ - 1 + ""))
            {
               break;
            }
            this.worldMapMcArr.push(this.frontMovieClip[_loc1_ + _loc3_]);
            this.worldMapObjArr.push(this.frontObj[_loc3_ - 1 + ""]);
            DisplayUtil.removeAllChildren(this.frontMovieClip[_loc2_ + _loc3_] as MovieClip);
            this.falgArr.push(this.frontMovieClip[_loc2_ + _loc3_]);
            _loc3_++;
         }
         this.setMouseEvent();
         this.anchorPiont();
         API.client.requestQueryMapFlagList();
      }
      
      public function anchorFalg(param1:Array) : void
      {
         var _loc5_:int = 0;
         var _loc2_:int = int(param1.length);
         var _loc3_:int = int(this.falgArr.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_)
            {
               if(param1[_loc4_].map_id == this.worldMapObjArr[_loc5_].mapid)
               {
                  MovieClip(this.falgArr[_loc5_]).addChild(PicTool.getJiaHuiPic(param1[_loc4_].flag_style));
                  MovieClip(this.falgArr[_loc5_]).width = 20;
                  MovieClip(this.falgArr[_loc5_]).height = 20;
                  MToolTipText.createToolTip(PopUpMananger.stage,MovieClip(this.falgArr[_loc5_]),param1[_loc4_].bangName);
               }
               _loc5_++;
            }
            _loc4_++;
         }
      }
      
      public function setMcPosition(param1:DisplayObject, param2:Number, param3:Number) : void
      {
         if(Boolean(param1) && Boolean(this._mapObj))
         {
            param1.x = (param2 + this._mapObj.centerX) / this.mapScaleBiLi;
            param1.y = (param3 + this._mapObj.centerY) / this.mapScaleBiLi;
         }
      }
      
      private function adddoor(param1:Object) : void
      {
         var _loc2_:SmallMapHelper = SmallMapHelper.getDoorMC(param1.name);
         this.portContainer.addChild(_loc2_);
         this.addMouseListener(_loc2_);
         this.setMcPosition(_loc2_,param1.x,param1.y);
      }
      
      private function oncompleteFront(param1:Event) : void
      {
         if(Boolean(this.MCAsyn_WorldMap_front) && this.MCAsyn_WorldMap_front.ready)
         {
            this.frontMovieClip = this.MCAsyn_WorldMap_front.data;
            this.frontMovieClip.x = this._x;
            this.frontMovieClip.y = this._y;
            this.worldMapContainer.addChild(this.frontMovieClip);
            this.getWorldMapChildMc();
         }
      }
      
      private function setMouseEvent() : void
      {
         var _loc1_:int = int(this.worldMapMcArr.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            if(this.worldMapMcArr[_loc2_])
            {
               MovieClip(this.worldMapMcArr[_loc2_]).addEventListener(MouseEvent.CLICK,this.onClickMc);
               MovieClip(this.worldMapMcArr[_loc2_]).addEventListener(MouseEvent.MOUSE_OVER,this.onClickOverMc);
               MovieClip(this.worldMapMcArr[_loc2_]).addEventListener(MouseEvent.MOUSE_OUT,this.onClickOutMc);
               MovieClip(this.worldMapMcArr[_loc2_]).buttonMode = true;
            }
            _loc2_++;
         }
      }
      
      public function setNpcStatus(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:SmallMapHelper = null;
         var _loc5_:SmallMapHelper = null;
         if(this.dicNpcIdToTip[param1])
         {
            _loc4_ = this.dicNpcIdToTip[param1] as SmallMapHelper;
            _loc5_ = SmallMapHelper.getNPCMC(_loc4_.helperName,param2,param3);
            _loc5_.x = _loc4_.x;
            _loc5_.y = _loc4_.y;
            this.removeMouseListener(_loc4_);
            this.npcContainer.removeChild(_loc4_);
            this.npcContainer.addChild(_loc5_);
            this.dicNpcIdToTip[param1] = _loc5_;
            this.addMouseListener(_loc5_);
         }
      }
   }
}

