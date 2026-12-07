package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.friends.ShituListManage;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFormatAlign;
   
   public class TakePrizeWindow extends UIWindow
   {
      
      private var _background2:Sprite;
      
      private var _background3:Sprite;
      
      private var _indexEnd:int = 10;
      
      private var _level:MLabel;
      
      private var _line:Sprite;
      
      private var _indexBegin:int = 0;
      
      private var _say_2:TextField;
      
      private var _say_1:TextField;
      
      private var _name:MLabel;
      
      private var _shengwang:MLabel;
      
      private var _jingyan:MLabel;
      
      private var pageItems:int = 10;
      
      private var _pageComponent:PageComponent;
      
      private var data:Array;
      
      private var _list:List;
      
      public function TakePrizeWindow()
      {
         super(470,550);
         this.init();
         this.dolayout();
      }
      
      private function newMLabel(param1:String, param2:int, param3:int = 20, param4:uint = 16777215) : MLabel
      {
         var _loc5_:MLabel = BaseUtil.getLabel(param1,param4);
         _loc5_.width = param2;
         _loc5_.height = param3;
         _loc5_.adjustContent = false;
         _loc5_.align = TextFormatAlign.CENTER;
         addChild(_loc5_);
         return _loc5_;
      }
      
      private function removePageContainer() : void
      {
         if(this._pageComponent)
         {
            this._pageComponent.destroy();
            this._pageComponent = null;
         }
      }
      
      private function init() : void
      {
         this.data = [];
         this.newBackground();
         this._name = this.newMLabel(LangUtil.get("RANK_LIST_NAME"),140);
         this._level = this.newMLabel(LangUtil.get("CHARACTOR_LEVEL"),54);
         this._jingyan = this.newMLabel(LangUtil.get("TAKEPRIZE_JIANGLI"),95);
         this._shengwang = this.newMLabel(LangUtil.get("TAKEPRIZE_JIANGLI_1"),95);
         this._line = new LineHPicF();
         this._line.height = 2;
         addChild(this._line);
         this._list = new List();
         this._list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._list.verticalScrollPolicy = ScrollPolicy.ON;
         this._list.verticalScrollPosition = 0;
         this._list.rowHeight = 24;
         this._list.width = this._background3.width - 4;
         this._list.height = 240;
         this._list.setStyle("cellRenderer",TakePrizeWindowCell);
         this._list.addEventListener(ListEvent.ITEM_CLICK,this.onClickList,false,0,true);
         addChild(this._list);
         this._say_1 = new TextField();
         this._say_1.wordWrap = this._say_1.multiline = true;
         this._say_1.mouseEnabled = this._say_1.selectable = false;
         this._say_1.width = this._background2.width - 8;
         this._say_1.textColor = UIConfig.UI_ORANGE;
         this._say_1.htmlText = LangUtil.get("TAKEPRIZE_JIANGLI_2");
         this._say_1.height = this._say_1.textHeight + 5;
         addChild(this._say_1);
         this._say_2 = new TextField();
         this._say_2.wordWrap = this._say_2.multiline = true;
         this._say_2.mouseEnabled = this._say_2.selectable = false;
         this._say_2.width = this._say_1.width;
         this._say_2.textColor = UIConfig.UI_ORANGE;
         this._say_2.htmlText = LangUtil.get("TAKEPRIZE_JANGLI_3");
         this._say_2.height = this._say_2.textHeight + 5;
         this._say_2.filters = BaseUtil.getGlowFilter();
         addChild(this._say_2);
      }
      
      override public function initWindow() : void
      {
         this.setData();
      }
      
      private function onClickList(param1:ListEvent) : void
      {
      }
      
      private function newBackground() : void
      {
         this._background2 = new MYellow_background();
         this._background2.width = background.width - 12;
         addChild(this._background2);
         this._background3 = new MPane_background();
         this._background3.width = this._background2.width - 10;
         this._background3.height = 275;
         addChild(this._background3);
         title = LangUtil.get("TAKEPRIZE_JIANGLI_4");
      }
      
      private function dolayout() : void
      {
         this._background2.x = 6;
         this._background2.y = 39;
         this._say_1.x = this._background2.x + 4;
         this._say_1.y = this._background2.y + 4;
         this._background3.x = 11;
         this._background3.y = this._say_1.y + this._say_1.height + 2;
         this._name.x = this._background3.x;
         this._name.y = this._background3.y + 4;
         this._level.x = this._name.x + this._name.width;
         this._level.y = this._name.y;
         this._jingyan.x = this._level.x + this._level.width;
         this._jingyan.y = this._name.y;
         this._shengwang.x = this._jingyan.x + this._jingyan.width;
         this._shengwang.y = this._name.y;
         this._line.x = this._background3.x;
         this._line.y = this._name.y + this._name.height + 2;
         this._line.width = this._background3.width;
         this._list.x = this._line.x;
         this._list.y = this._line.y + this._line.height + 2;
         this._say_2.x = this._say_1.x;
         this._say_2.y = this._background3.y + this._background3.height + 4 + 15;
         this._background2.height = this._say_2.y + this._say_2.height + 5 - 39;
         background.height = this._background2.y + this._background2.height + 5;
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         var _loc2_:DataProvider = null;
         this._indexBegin = this._pageComponent.indexBegin;
         this._indexEnd = this._pageComponent.indexEnd;
         _loc2_ = new DataProvider(this.data.slice(this._indexBegin,this._indexEnd));
         this._list.dataProvider = _loc2_;
         this._list.verticalScrollPosition = 0;
      }
      
      public function setData() : void
      {
         var _loc1_:DataProvider = null;
         var _loc2_:int = 0;
         this.data = ShituListManage.getIntance().gainList;
         if(this.data.length < this.pageItems)
         {
            _loc1_ = new DataProvider(this.data);
         }
         else
         {
            _loc1_ = new DataProvider(this.data.slice(this._indexBegin,this._indexEnd));
         }
         this._list.dataProvider = _loc1_;
         this._list.verticalScrollPosition = 0;
         this.removePageContainer();
         if(!this._pageComponent)
         {
            _loc2_ = this.data.length < 0 ? 0 : int(this.data.length);
            this._pageComponent = new PageComponent(_loc2_,this.pageItems);
            this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
            this._pageComponent.x = this._background2.x + (this._background2.width - this._pageComponent.width) / 2;
            this._pageComponent.y = this._list.y + this._list.height + 4;
            addChild(this._pageComponent);
         }
      }
   }
}

