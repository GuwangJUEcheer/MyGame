package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.CommonListSkin2;
   import com.mxw.uifl.controls.marry.MarryTableManager;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class MarryListPane extends Sprite
   {
      
      private var songHongBaoBtn:MButton3;
      
      private var _data:Array;
      
      private var _background:DisplayObject;
      
      private var _listSkin:CommonListSkin2;
      
      private var lingHongBaoBtn:MButton3;
      
      private var _pageComponent:PageComponent;
      
      private var marryHelpBtn:MButton3;
      
      private var charsList:List;
      
      public function MarryListPane()
      {
         super();
         this.createChildren();
      }
      
      private function changeBtnStats(param1:int, param2:int) : void
      {
         this.songHongBaoBtn.enabled = true;
         if(param1 == API.dataCenter.stats.id || param2 == API.dataCenter.stats.id)
         {
            this.songHongBaoBtn.enabled = false;
         }
      }
      
      private function requestData(param1:int = 0, param2:int = 12) : void
      {
         var _loc3_:Array = this._data;
         param2 = param2 >= _loc3_.length ? int(_loc3_.length) : param2;
         var _loc4_:Array = _loc3_.slice(param1,param2);
         this.charsList.dataProvider = new DataProvider(_loc4_);
         this.charsList.selectedIndex = 0;
         this.charsList.selectedItem = _loc4_[0];
         this.__selectMarryList(null);
      }
      
      private function songHbHandler(param1:MouseEvent) : void
      {
         if(this.charsList.selectedItem)
         {
            MarryTableManager.getInstance().requestSongHongBaoCount(this.charsList.selectedItem.mPlayerId,this.charsList.selectedItem.channel);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("MARRY_LIST_TISHI"));
         }
      }
      
      private function marryHelpHandler(param1:MouseEvent) : void
      {
         MarryTableManager.getInstance().openMarryJuBanWindow(false);
      }
      
      private function __selectMarryList(param1:Event) : void
      {
         MarryTableManager.getInstance().mPlayerId = this.charsList.selectedItem.mPlayerId;
         MarryTableManager.getInstance().nPlayerId = this.charsList.selectedItem.nPlayerId;
         MarryTableManager.getInstance().mPlayerName = this.charsList.selectedItem.mName;
         MarryTableManager.getInstance().nPlayerName = this.charsList.selectedItem.nName;
         MarryTableManager.getInstance().marryType = this.charsList.selectedItem.type;
         MarryTableManager.getInstance().marryCannel = this.charsList.selectedItem.channel;
         this.changeBtnStats(this.charsList.selectedItem.mPlayerId,this.charsList.selectedItem.nPlayerId);
      }
      
      private function lingHbHandler(param1:MouseEvent) : void
      {
         MarryTableManager.getInstance().requestLingQuHongBao(0);
      }
      
      private function createChildren() : void
      {
         this._background = new MPane_background();
         this._background.width = 489;
         this._background.height = 326;
         addChild(this._background);
         var _loc1_:Point = new Point(10,UIConfig.BORDER_GAP);
         var _loc2_:Number = 60;
         this.createListLable(LangUtil.get("MARRY_GUIMO"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 100;
         this.createListLable(LangUtil.get("MARRY_SHIJIAN"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(LangUtil.get("MARRY_ZHUANGTAI"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 2 * 80;
         this.createListLable(LangUtil.get("MARRY_MPLAYER"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(LangUtil.get("MARRY_XIANLU"),_loc1_,_loc2_,false);
         this._listSkin = new CommonListSkin2(483,269,12);
         this._listSkin.x = UIConfig.CONTENT_GAP;
         this._listSkin.bgVisible = false;
         addChild(this._listSkin);
         this.songHongBaoBtn = new MButtonF();
         this.songHongBaoBtn.width = UIConfig.btn_width_four;
         this.songHongBaoBtn.x = (489 - this.songHongBaoBtn.width) / 2;
         this.songHongBaoBtn.y = 333;
         this.songHongBaoBtn.text = LangUtil.get("MARRY_SONGHONGBAO_BTN");
         this.songHongBaoBtn.addEventListener(MouseEvent.CLICK,this.songHbHandler,false,0,true);
         addChild(this.songHongBaoBtn);
         this.marryHelpBtn = new MButtonF();
         this.marryHelpBtn.width = UIConfig.btn_width_four;
         this.marryHelpBtn.x = this.songHongBaoBtn.x - this.marryHelpBtn.width - 50;
         this.marryHelpBtn.y = 333;
         this.marryHelpBtn.text = LangUtil.get("MARRY_HELP_BTN");
         this.marryHelpBtn.addEventListener(MouseEvent.CLICK,this.marryHelpHandler,false,0,true);
         addChild(this.marryHelpBtn);
         this.lingHongBaoBtn = new MButtonF();
         this.lingHongBaoBtn.width = UIConfig.btn_width_four;
         this.lingHongBaoBtn.x = this.songHongBaoBtn.x + this.lingHongBaoBtn.width + 50;
         this.lingHongBaoBtn.y = 333;
         this.lingHongBaoBtn.text = LangUtil.get("MARRY_LIST_MYHONGBAO_BTN");
         this.lingHongBaoBtn.addEventListener(MouseEvent.CLICK,this.lingHbHandler,false,0,true);
         addChild(this.lingHongBaoBtn);
         this.charsList = new List();
         this.charsList.x = this._listSkin.x + 2;
         this.charsList.y = this._listSkin.y + 27;
         this.charsList.width = this._listSkin.width - 4;
         this.charsList.height = this._listSkin.height - 27;
         this.charsList.setStyle("cellRenderer",MarryListPaneCell);
         this.charsList.rowHeight = 22;
         this.charsList.rowCount = 12;
         this.charsList.horizontalScrollPolicy = this.charsList.verticalScrollPolicy = ScrollPolicy.OFF;
         this.charsList.addEventListener(Event.CHANGE,this.__selectMarryList,false,0,true);
         addChild(this.charsList);
         this._data = [];
         this._pageComponent = new PageComponent(this._data.length,12,5);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
         this._pageComponent.x = this._listSkin.x + (this._listSkin.width - this._pageComponent.width) >> 1;
         this._pageComponent.y = this._listSkin.y + this._listSkin.height + UIConfig.BORDER_GAP;
         addChild(this._pageComponent);
      }
      
      private function createPage(param1:Array) : void
      {
         if(param1.length > 0)
         {
            this.requestData();
            this._pageComponent.reset(param1.length,12);
         }
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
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
      
      public function get data() : Object
      {
         return this._data;
      }
      
      public function setData(param1:Array) : void
      {
         this._data = param1;
         if(Boolean(param1) && param1.length > 0)
         {
            this.songHongBaoBtn.enabled = true;
            this.createPage(param1);
         }
         else
         {
            this.songHongBaoBtn.enabled = false;
            this.charsList.dataProvider = new DataProvider();
         }
      }
   }
}

