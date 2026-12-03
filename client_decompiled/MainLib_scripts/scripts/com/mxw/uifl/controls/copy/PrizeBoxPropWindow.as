package com.mxw.uifl.controls.copy
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.item.ItemList;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.events.CopyWindowEvent;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.utils.setTimeout;
   
   public class PrizeBoxPropWindow extends MWindow
   {
      
      private var listBg:Sprite;
      
      private var background2:Sprite;
      
      private var _width:int = 178;
      
      private var btn:MButton3;
      
      private var _listData:Array;
      
      private var _objectId:int;
      
      private var list:List;
      
      public function PrizeBoxPropWindow()
      {
         super();
         this.init();
      }
      
      public function setData(param1:int, param2:ItemList) : void
      {
         this._objectId = param1;
         this._listData = ItemFactory.ItemList2Array(param2);
         this.setListData();
      }
      
      private function onClickItemCell(param1:CopyWindowEvent) : void
      {
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.addNotice(LangUtil.get("SUCCESS_WINDOW_PACK_FULL"));
            return;
         }
         var _loc2_:int = this._listData.indexOf(param1.item);
         if(_loc2_ != -1)
         {
            this._listData.splice(_loc2_,1);
            API.client.requestBaoXiang_getItem(this._objectId,_loc2_);
            this.setListData();
         }
      }
      
      private function setListData() : void
      {
         this.removeListData();
         if(this._listData.length > 4)
         {
            this._width = 194;
         }
         else
         {
            this._width = 178;
         }
         this.dolayout();
         var _loc1_:DataProvider = new DataProvider(this._listData);
         this.list.dataProvider = _loc1_;
         setTimeout(this.setVerticalScrollPosition,100);
      }
      
      private function removeListData() : void
      {
         this.list.removeAll();
      }
      
      private function dolayout() : void
      {
         background.width = this._width;
         this.background2.width = background.width - 12;
         this.listBg.width = this.background2.width - 10;
         this.background2.x = 6;
         this.background2.y = 30;
         this.btn.x = background.x + (background.width - this.btn.width) >> 1;
         this.btn.y = this.background2.y + 5;
         this.listBg.x = 11;
         this.listBg.y = this.btn.y + this.btn.height + 4;
         this.list.x = this.listBg.x + 2;
         this.list.y = this.listBg.y;
         this.list.setSize(this.listBg.width - 4,this.listBg.height);
         this.background2.height = this.listBg.y + this.listBg.height + 4 - this.background2.y;
         background.height = this.background2.y + this.background2.height + 4;
         title = LangUtil.get("PRIZEBOX_PROP_WINDOW_TITLE");
      }
      
      private function init() : void
      {
         isSmallBackground = true;
         this.newBackground();
         this.btn = new MButtonF();
         this.btn.width = UIConfig.btn_width_four;
         this.btn.text = LangUtil.get("PRIZEBOX_PROP_WINDOW_GET_ALL");
         addChild(this.btn);
         this.btn.addEventListener(MouseEvent.CLICK,this.onClickBtn,false,0);
         this.list = new List();
         this.list.setStyle("cellRenderer",PrizeBoxPropCell);
         this.list.verticalScrollPosition = 0;
         this.list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.list.verticalScrollPolicy = ScrollPolicy.AUTO;
         this.list.rowHeight = 42;
         addChild(this.list);
         EventManager.addEventListener(CopyWindowEvent.PRIZEBOX_ITEM,this.onClickItemCell);
         this.dolayout();
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
         API.client.requestBaoXiang_close(this._objectId);
      }
      
      private function onClickBtn(param1:MouseEvent) : void
      {
         if(this._listData.length + API.dataCenter.commonItems.length <= API.dataCenter.commonSlots)
         {
            API.client.requestBaoXiang_getAll(this._objectId);
         }
         else
         {
            API.ui.addNotice(LangUtil.get("ITEM_GRID_NOT_SPACE"));
         }
      }
      
      private function setVerticalScrollPosition() : void
      {
         this.list.verticalScrollPosition = 0;
      }
      
      private function newBackground() : void
      {
         background = new MWindowSmall_background();
         background.width = 194;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         addChild(this.background2);
         this.listBg = new MPane_background();
         this.listBg.height = 170;
         addChild(this.listBg);
      }
   }
}

