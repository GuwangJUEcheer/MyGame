package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.CommonListSkin2;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.TroopWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class NearTroopsPane extends Sprite
   {
      
      public var refreshBtn:MButton3;
      
      private var _leftSkin:CommonListSkin2;
      
      private var _data:Array;
      
      private var _duiWuChengYuan:DisplayObject;
      
      private var _background:DisplayObject;
      
      public var applyBtn:MButton3;
      
      private var troopList:List;
      
      private var memberList:List;
      
      private var _currentDuiWuList:DisplayObject;
      
      private var _pageComponent:PageComponent;
      
      private var _rightSkin:CommonListSkin2;
      
      public function NearTroopsPane()
      {
         super();
         this.createChildren();
         this.init();
      }
      
      public function srueToApply() : void
      {
         var _loc1_:TroopWindowEvent = null;
         if(Boolean(this.troopList.selectedItem.members) && this.troopList.selectedItem.members.length < 6)
         {
            this.applyBtn.enabled = false;
            _loc1_ = new TroopWindowEvent(TroopWindowEvent.APPLY_TROOP);
            _loc1_.troopId = this.troopList.selectedItem.troopId;
            EventManager.dispatchEvent(_loc1_);
         }
         else
         {
            API.ui.addNotice(CN.TROOP_MEMBER_MAX);
         }
      }
      
      private function __refresh(param1:MouseEvent) : void
      {
         this.refreshBtn.enabled = false;
         this.memberList.dataProvider = new DataProvider();
         this.removePageContainer();
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.REQUEST_NEAR_TROOPS);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function __apply(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.srueToApply);
         }
         else
         {
            this.srueToApply();
         }
      }
      
      private function init() : void
      {
         this._currentDuiWuList = BaseUtil.getLabel2(LangUtilUI.get("UI_60"),102);
         this._currentDuiWuList.x = 94;
         this._currentDuiWuList.y = 8;
         addChild(this._currentDuiWuList);
         this._duiWuChengYuan = BaseUtil.getLabel2(LangUtilUI.get("UI_39"),56);
         this._duiWuChengYuan.x = 370;
         this._duiWuChengYuan.y = 8;
         addChild(this._duiWuChengYuan);
         this.refreshBtn.isDelay = true;
         this.refreshBtn.text = CN.TROOP_NEAR_REFRESH_BTN;
         this.applyBtn.text = CN.TROOP_NEAR_APPLY_BTN;
         this.refreshBtn.enabled = this.applyBtn.enabled = false;
         this.refreshBtn.addEventListener(MouseEvent.CLICK,this.__refresh,false,0,true);
         this.applyBtn.addEventListener(MouseEvent.CLICK,this.__apply,false,0,true);
         this.troopList = new List();
         this.troopList.x = this._leftSkin.x + 2;
         this.troopList.y = this._leftSkin.y + 27;
         this.troopList.width = this._leftSkin.width - 4;
         this.troopList.height = this._leftSkin.height - 27;
         this.troopList.setStyle("cellRenderer",NearTroopsPaneTroopCell);
         this.troopList.rowHeight = 22;
         this.troopList.rowCount = 11;
         this.troopList.horizontalScrollPolicy = this.troopList.verticalScrollPolicy = ScrollPolicy.OFF;
         this.troopList.addEventListener(ListEvent.ITEM_CLICK,this.__selectTroop,false,0,true);
         addChild(this.troopList);
         this.memberList = new List();
         this.memberList.x = this._rightSkin.x + 2;
         this.memberList.y = this._rightSkin.y + 27;
         this.memberList.width = this._rightSkin.width - 4;
         this.memberList.height = this._rightSkin.height - 27;
         this.memberList.setStyle("cellRenderer",NearTroopsPaneMemberCell);
         this.memberList.rowHeight = 22;
         this.memberList.rowCount = 6;
         this.memberList.horizontalScrollPolicy = this.memberList.verticalScrollPolicy = ScrollPolicy.OFF;
         addChild(this.memberList);
      }
      
      private function requestData(param1:int = 0, param2:int = 9) : void
      {
         param2 = param2 >= this._data.length ? int(this._data.length) : param2;
         this.troopList.dataProvider = new DataProvider(this._data.slice(param1,param2));
      }
      
      private function createChildren() : void
      {
         this._background = new MPane_background();
         this._background.width = 489;
         this._background.height = 326;
         addChild(this._background);
         this._leftSkin = new CommonListSkin2(297,269,11);
         this._leftSkin.x = 3;
         this._leftSkin.y = 26;
         addChild(this._leftSkin);
         this._rightSkin = new CommonListSkin2(185,269,6);
         this._rightSkin.x = 301;
         this._rightSkin.y = 26;
         addChild(this._rightSkin);
         var _loc1_:Point = new Point(6,32);
         var _loc2_:Number = 130;
         this.createListLable(LangUtil.get("TROOP_MANIFESTO"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 80;
         this.createListLable(LangUtil.get("TROOP_NEAR_LEADER_LABEL"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 40;
         this.createListLable(LangUtil.get("CHARACTOR_LEVEL"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 40;
         this.createListLable(LangUtil.get("TROOP_NEAR_MEMBER_COUNT_LABEL"),_loc1_,_loc2_,false);
         _loc1_.x = 301;
         _loc2_ = 80;
         this.createListLable(LangUtil.get("TROOP_NEAR_MEMBER_NAME"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 40;
         this.createListLable(LangUtil.get("CHARACTOR_LEVEL"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 65;
         this.createListLable(LangUtil.get("CHARACTOR_JOB"),_loc1_,_loc2_,false);
         this.refreshBtn = new MButtonF();
         this.refreshBtn.width = UIConfig.btn_width_four;
         this.refreshBtn.x = 110;
         this.refreshBtn.y = 333;
         addChild(this.refreshBtn);
         this.applyBtn = new MButtonF();
         this.applyBtn.width = UIConfig.btn_width_four;
         this.applyBtn.x = 352;
         this.applyBtn.y = 333;
         addChild(this.applyBtn);
      }
      
      private function __selectTroop(param1:ListEvent) : void
      {
         this.memberList.dataProvider = new DataProvider(param1.item.members);
         this.applyBtn.enabled = !API.dataCenter.isInTroop(API.dataCenter.stats.id);
      }
      
      public function setData(param1:Array) : void
      {
         this._data = param1;
         if(Boolean(param1) && param1.length > 0)
         {
            this.createPage();
         }
         else
         {
            this.troopList.dataProvider = new DataProvider();
         }
         this.refreshBtn.enabled = true;
      }
      
      private function removePageContainer() : void
      {
         this.troopList.dataProvider = new DataProvider();
         if(this._pageComponent)
         {
            this._pageComponent.destroy();
            this._pageComponent = null;
         }
      }
      
      public function get data() : Object
      {
         return this._data;
      }
      
      private function createPage() : void
      {
         if(this._data.length > 0)
         {
            this._pageComponent = new PageComponent(this._data.length,11,5);
            this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
            this._pageComponent.x = this._leftSkin.x + (this._leftSkin.width - this._pageComponent.width) >> 1;
            this._pageComponent.y = this._leftSkin.y + this._leftSkin.height + 3;
            addChild(this._pageComponent);
            this.requestData();
         }
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_WHITE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
   }
}

