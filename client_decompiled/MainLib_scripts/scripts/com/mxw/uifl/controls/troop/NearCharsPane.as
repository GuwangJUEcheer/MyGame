package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.CommonListSkin2;
   import com.mxw.uifl.events.TroopWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class NearCharsPane extends Sprite
   {
      
      public var refreshBtn:MButton3;
      
      private var _data:Array;
      
      private var _background:DisplayObject;
      
      private var _searchData:Array;
      
      public var inviteBtn:MButton3;
      
      public var searchBtn:MButton3;
      
      private var _listSkin:CommonListSkin2;
      
      private var charsList:List;
      
      public var showCharInfoBtn:MButton3;
      
      public var searchLabel:MLabel;
      
      private var _pageComponent:PageComponent;
      
      public var keywordsText:MTextInput2;
      
      public function NearCharsPane()
      {
         super();
         this.createChildren();
         this.init();
      }
      
      public function setData(param1:Array) : void
      {
         this._data = param1;
         if(Boolean(param1) && param1.length > 0)
         {
            this._searchData = [];
            this.createPage(param1);
         }
         else
         {
            this.charsList.dataProvider = new DataProvider();
         }
         this.refreshBtn.enabled = true;
      }
      
      private function createChildren() : void
      {
         this._background = new MPane_background();
         this._background.width = 489;
         this._background.height = 326;
         addChild(this._background);
         this._listSkin = new CommonListSkin2(483,269,11);
         this._listSkin.x = 3;
         this._listSkin.y = 30;
         addChild(this._listSkin);
         this.searchLabel = new MGlowLabel();
         this.searchLabel.adjustContent = false;
         this.searchLabel.width = 254;
         this.searchLabel.setPosition(6,6);
         this.searchLabel.align = "right";
         addChild(this.searchLabel);
         this.keywordsText = new MTextInput2();
         this.keywordsText.enableInput = true;
         this.keywordsText.width = 148;
         this.keywordsText.setPosition(this.searchLabel.x + this.searchLabel.width,this.searchLabel.y);
         addChild(this.keywordsText);
         this.searchBtn = new TroopWindowSearchBtn();
         this.searchBtn.x = this.keywordsText.x + this.keywordsText.width;
         this.searchBtn.y = this.searchLabel.y;
         addChild(this.searchBtn);
         var _loc1_:Point = new Point(10,35);
         var _loc2_:Number = 110;
         this.createListLable(LangUtil.get("CHARACTOR_NAME"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 40;
         this.createListLable(LangUtil.get("CHARACTOR_LEVEL"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 100;
         this.createListLable(LangUtil.get("CHARACTOR_JOB"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 110;
         this.createListLable(LangUtil.get("CHARACTOR_FAMILY"),_loc1_,_loc2_);
         _loc1_.x += _loc2_ + 2;
         _loc2_ = 110;
         this.createListLable(LangUtil.get("CHARACTOR_TITLE_NAME"),_loc1_,_loc2_,false);
         this.refreshBtn = new MButtonF();
         this.refreshBtn.width = UIConfig.btn_width_four;
         this.refreshBtn.x = 8;
         this.refreshBtn.y = 333;
         addChild(this.refreshBtn);
         this.showCharInfoBtn = new MButtonF();
         this.showCharInfoBtn.width = UIConfig.btn_width_four;
         this.showCharInfoBtn.x = 321;
         this.showCharInfoBtn.y = 333;
         addChild(this.showCharInfoBtn);
         this.inviteBtn = new MButtonF();
         this.inviteBtn.width = UIConfig.btn_width_four;
         this.inviteBtn.x = 408;
         this.inviteBtn.y = 333;
         addChild(this.inviteBtn);
      }
      
      private function __refresh(param1:MouseEvent) : void
      {
         this.refreshBtn.enabled = false;
         this.removePageContainer();
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.REQUEST_NEAR_CHARS);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function removePageContainer() : void
      {
         this.charsList.dataProvider = new DataProvider();
         if(this._pageComponent)
         {
            this._pageComponent.destroy();
            this._pageComponent = null;
         }
      }
      
      private function __search(param1:MouseEvent) : void
      {
         var _loc2_:Object = null;
         if(this.keywordsText.text.length > 0)
         {
            this._searchData = [];
            for each(_loc2_ in this._data)
            {
               if(_loc2_.charName.indexOf(this.keywordsText.text) != -1)
               {
                  this._searchData.push(_loc2_);
               }
            }
            this.removePageContainer();
            if(this._searchData.length == 0)
            {
               API.ui.addNotice(CN.TROOP_NEAR_SEARCH_NO_CHARS);
            }
            else
            {
               this.createPage(this._searchData);
            }
            this.refreshBtn.enabled = true;
         }
      }
      
      private function init() : void
      {
         this.searchLabel.text = CN.TROOP_SEARCH_LABEL;
         this.keywordsText.textField.maxChars = 20;
         this.searchBtn.addEventListener(MouseEvent.CLICK,this.__search,false,0,true);
         this.refreshBtn.isDelay = true;
         this.refreshBtn.text = CN.TROOP_NEAR_REFRESH_BTN;
         this.showCharInfoBtn.text = CN.TROOP_SHOW_CHAR_INFO_BTN;
         this.inviteBtn.text = CN.TROOP_INVITE_BUTTON;
         this.refreshBtn.enabled = this.showCharInfoBtn.enabled = this.inviteBtn.enabled = false;
         this.refreshBtn.addEventListener(MouseEvent.CLICK,this.__refresh,false,0,true);
         this.showCharInfoBtn.addEventListener(MouseEvent.CLICK,this.__showCharInfo,false,0,true);
         this.inviteBtn.addEventListener(MouseEvent.CLICK,this.__invite,false,0,true);
         this.charsList = new List();
         this.charsList.x = this._listSkin.x + 2;
         this.charsList.y = this._listSkin.y + 27;
         this.charsList.width = this._listSkin.width - 4;
         this.charsList.height = this._listSkin.height - 27;
         this.charsList.setStyle("cellRenderer",NearCharsPaneCell);
         this.charsList.rowHeight = 22;
         this.charsList.rowCount = 11;
         this.charsList.horizontalScrollPolicy = this.charsList.verticalScrollPolicy = ScrollPolicy.OFF;
         this.charsList.addEventListener(ListEvent.ITEM_CLICK,this.__selectChar,false,0,true);
         addChild(this.charsList);
      }
      
      private function __selectChar(param1:ListEvent) : void
      {
         this.showCharInfoBtn.enabled = true;
         if(!API.dataCenter.isInTroop(API.dataCenter.stats.id) || Boolean(API.dataCenter.isPartyLeader(API.dataCenter.stats.id)) && Boolean(API.dataCenter.partyStatus.partyCharacters.length < UIConfig.TROOP_MAX_NUM))
         {
            this.inviteBtn.enabled = true;
         }
         else
         {
            this.inviteBtn.enabled = false;
         }
      }
      
      private function requestData(param1:int = 0, param2:int = 10) : void
      {
         var _loc3_:Array = this._searchData.length == 0 ? this._data : this._searchData;
         param2 = param2 >= _loc3_.length ? int(_loc3_.length) : param2;
         var _loc4_:Array = _loc3_.slice(param1,param2);
         this.charsList.dataProvider = new DataProvider(_loc4_);
      }
      
      private function __invite(param1:MouseEvent) : void
      {
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.INVITE);
         _loc2_.charName = this.charsList.selectedItem.charName;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function createPage(param1:Array) : void
      {
         if(param1.length > 0)
         {
            this._pageComponent = new PageComponent(param1.length,11,5);
            this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
            this._pageComponent.x = this._listSkin.x + (this._listSkin.width - this._pageComponent.width) >> 1;
            this._pageComponent.y = this._listSkin.y + this._listSkin.height + 3;
            addChild(this._pageComponent);
            this.requestData();
         }
      }
      
      private function __showCharInfo(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(this.charsList.selectedItem.charId);
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
      
      public function get data() : Object
      {
         return this._data;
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
   }
}

