package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.TabButtonBar;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.List;
   import flash.events.Event;
   
   public class KuaFuCashShopWindow extends UIWindow
   {
      
      private var _jiFenLabel:MLabel;
      
      private var _list:List;
      
      private var _promptLabel:MLabel;
      
      private var _bottomLable:MLabel;
      
      private var _tabBar:TabButtonBar;
      
      public function KuaFuCashShopWindow()
      {
         super(640,425,true);
      }
      
      public function updateJiFen(param1:int) : void
      {
         var _loc2_:String = CN.replaceString(LangUtil.get("KUAFUCASHSHOP_CURRENT_JIFEN"),"<font color=\'#ffffff\'" > param1 + "</font>");
         this._jiFenLabel.htmlText = _loc2_;
      }
      
      private function selectedBtnHandler(param1:Event) : void
      {
         switch(this._tabBar.selectedIndex)
         {
            case 0:
            case 1:
            case 2:
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("KUAFUCASHSHOP_TITLE");
         this._tabBar = new TabButtonBar(MTabButtonF);
         this._tabBar.x = _contentBg.x + 10;
         this._tabBar.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._tabBar.dataProvider = LangUtil.get("KUAFUCASHSHOP_TABBUTTON_NAMES").split(",");
         this._tabBar.addEventListener(TabButtonBar.SELECTED_BUTTON,this.selectedBtnHandler,false,0,true);
         addChild(this._tabBar);
         this._promptLabel = BaseUtil.getLabel(LangUtil.get("KUAFUCASHSHOP_PROMPT_TEXT"),UIConfig.UI_RED);
         this._promptLabel.setPosition(200,this._tabBar.y - 2);
         addChild(this._promptLabel);
         this._list = new List();
         this._list.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._list.y = this._tabBar.y + 20;
         this._list.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._list.height = _contentBg.height - UIConfig.BORDER_GAP - 25;
         this._list.setStyle("cellRenderer",KuaFuCashShopCell);
         addChild(this._list);
         this._jiFenLabel = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this._jiFenLabel.setPosition(UIConfig.BORDER_GAP,_height - UIConfig.BORDER_GAP);
         addChild(this._jiFenLabel);
         this._bottomLable = BaseUtil.getLabel(CN.replaceString(LangUtil.get("KUAFUCASHSHOP_PROMPT_TEXT"),KuaFuManager.KUA_FU_LEVEL));
         this._bottomLable.width = _width;
         this._bottomLable.adjustContent = false;
         this._bottomLable.align = "center";
         this._bottomLable.y = this._jiFenLabel.y;
         addChild(this._bottomLable);
      }
   }
}

