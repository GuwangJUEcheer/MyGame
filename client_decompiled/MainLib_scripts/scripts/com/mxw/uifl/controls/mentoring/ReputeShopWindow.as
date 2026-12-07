package com.mxw.uifl.controls.mentoring
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.friends.ShituListManage;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.Sprite;
   
   public class ReputeShopWindow extends UIWindow
   {
      
      private var _background2:Sprite;
      
      private var _background3:Sprite;
      
      private var _data:Array = [];
      
      private var _label:MLabel;
      
      private var _list:List;
      
      public function ReputeShopWindow()
      {
         super(640,389);
         this.init();
         this.setData();
      }
      
      override public function initWindow() : void
      {
         this.getShopData();
         this.setData();
      }
      
      private function newBackground() : void
      {
         this._background2 = new MYellow_background();
         this._background2.x = 6;
         this._background2.y = 39;
         this._background2.width = background.width - 12;
         this._background2.height = 344;
         addChild(this._background2);
         this._background3 = new MPane_background();
         this._background3.x = 11;
         this._background3.y = 44;
         this._background3.width = this._background2.width - 10;
         this._background3.height = 314;
         addChild(this._background3);
         title = LangUtil.get("REPUTE_SHOP_WINDOW_TITLE");
      }
      
      private function init() : void
      {
         this.newBackground();
         this._list = new List();
         this._list.x = this._background3.x;
         this._list.y = this._background3.y;
         this._list.horizontalScrollPolicy = ScrollPolicy.OFF;
         this._list.verticalScrollPolicy = ScrollPolicy.ON;
         this._list.verticalScrollPosition = 0;
         this._list.rowHeight = 62;
         this._list.width = this._background3.width - 10;
         this._list.height = 310;
         this._list.setStyle("cellRenderer",ReputeShopWindowCell);
         addChild(this._list);
         this._label = BaseUtil.getLabel("");
         this._label.adjustContent = false;
         this._label.setSize(this._background3.width,20);
         this._label.x = this._background3.x;
         this._label.y = this._background3.y + this._background3.height + 4;
         addChild(this._label);
      }
      
      private function getShopData() : void
      {
         this._data = StringTool.getTutorShopData();
      }
      
      public function setData() : void
      {
         var _loc1_:DataProvider = null;
         if(this._data.length)
         {
            _loc1_ = new DataProvider(this._data);
            this._list.dataProvider = _loc1_;
            this._list.verticalScrollPosition = 0;
         }
         this.updateFame();
      }
      
      public function updateFame() : void
      {
         if(ShituListManage.getIntance().expAndFameData)
         {
            this._label.htmlText = CN.replaceString(LangUtil.get("REPUTE_SHOP_WINDOW_LABEL_TEXT"),ShituListManage.getIntance().expAndFameData.fame);
         }
         else
         {
            this._label.htmlText = CN.replaceString(LangUtil.get("REPUTE_SHOP_WINDOW_LABEL_TEXT"),0);
         }
      }
   }
}

