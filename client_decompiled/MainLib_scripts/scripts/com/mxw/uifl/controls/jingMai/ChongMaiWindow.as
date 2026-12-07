package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MComboBox;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.CallaterManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class ChongMaiWindow extends UIWindow
   {
      
      private var _pointItem:FormItem2;
      
      private var _checkBox:MCheckBox;
      
      private var _chongMaiBtn:MButton3;
      
      private var _gainItem:FormItem2;
      
      private var _line:DisplayObject;
      
      private var _pointData:JingMaiInfoData;
      
      private var _requireTextArea:TextArea2;
      
      private var _zhenQiItem:FormItem2;
      
      private var _tongRenBox:ItemCaiLiaoBox;
      
      private var _chongMaiStr:String;
      
      private var _borderSkin:DisplayObject;
      
      private var _geLabel:MGlowLabel;
      
      private var _comboBox:MComboBox;
      
      private var _promptTextArea:TextArea2;
      
      public function ChongMaiWindow()
      {
         super(287,288,true);
         isDestroy = false;
         startDragY = -1;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.updateCell);
         PopUpMananger.removeWindow(this);
      }
      
      private function clickChenckBoxHandler(param1:MouseEvent) : void
      {
         this._comboBox.enabled = this._checkBox.selected;
         this.selectedTongRenHandler(null);
      }
      
      public function showWindow(param1:JingMaiInfoData) : void
      {
         if(!parent)
         {
            PopUpMananger.centerWindow(this,true);
         }
         this._pointData = param1;
         var _loc2_:int = JingMaiSource.getInstance().maiData.listId;
         this._chongMaiStr = CN.CHONG_MAI_WINDOW_BENCI_XIAOHAO_1;
         if(_loc2_ == 0)
         {
            this._geLabel.visible = this._checkBox.visible = this._comboBox.visible = this._tongRenBox.visible = true;
            this._tongRenBox.itemCell.itemData = JingMaiSource.getInstance().getJingMaiTongRen();
            this.updateCell(null);
            this._comboBox.enabled = this._checkBox.selected = UIConfig.userCfg.bamen.useTongRen;
            this._comboBox.selectedIndex = UIConfig.userCfg.bamen.count;
            this._promptTextArea.htmlText = CN.CHONG_MAI_PROMPT_1;
            this._borderSkin.height = 94;
            this._borderSkin.y = this._promptTextArea.y + 40;
            this._requireTextArea.y = this._borderSkin.y + UIConfig.BORDER_GAP + 12;
            this._requireTextArea.x = this._checkBox.x + 20;
         }
         else
         {
            this._geLabel.visible = this._checkBox.visible = this._comboBox.visible = this._tongRenBox.visible = false;
            this._checkBox.selected = false;
            this._promptTextArea.htmlText = CN.CHONG_MAI_PROMPT_1 + "<br/>" + (_loc2_ == 1 ? CN.CHONG_MAI_PROMPT_2 : CN.CHONG_MAI_PROMPT_3);
            this._borderSkin.height = 79;
            this._borderSkin.y = this._promptTextArea.y + 56;
            this._requireTextArea.y = this._borderSkin.y + 18;
            this._requireTextArea.x = this._checkBox.x + 10;
         }
         this._pointItem.contentText = param1.name;
         this._gainItem.contentText = JingMaiSource.getInstance().getPropString(param1.strengthProp,param1.strengthValue);
         this._zhenQiItem.contentText = API.dataCenter.stats.zq + "";
         this.selectedTongRenHandler(null);
      }
      
      private function updateCell(param1:Event) : void
      {
         this._tongRenBox.itemCell.label = this._tongRenBox.count + "";
         this._tongRenBox.hasItem();
      }
      
      private function updateUserCfg() : void
      {
         UIConfig.userCfg.bamen = {
            "useTongRen":this._checkBox.selected,
            "count":this._comboBox.selectedIndex
         };
      }
      
      public function update() : void
      {
         CallaterManager.callater(this.showWindow,this._pointData);
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         title = LangUtil.get("CHONGMAI_TITLE");
         this._pointItem = new FormItem2(true);
         this._pointItem.setTitleAndContentSize(131,127);
         this._pointItem.title = LangUtil.get("CHONGMAI_JIJIANGDATONGXUEDAO");
         this._pointItem.contentField.align = "left";
         this._pointItem.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._pointItem.y = _contentBg.y + 7;
         addChild(this._pointItem);
         this._gainItem = new FormItem2(true);
         this._gainItem.setTitleAndContentSize(131,127);
         this._gainItem.title = LangUtil.get("CHONGMAI_KAITONGHUODE");
         this._gainItem.contentField.align = "left";
         this._gainItem.x = this._pointItem.x;
         this._gainItem.y = this._pointItem.y + 22;
         addChild(this._gainItem);
         this._zhenQiItem = new FormItem2(true);
         this._zhenQiItem.setTitleAndContentSize(131,127);
         this._zhenQiItem.title = LangUtil.get("CHONGMAI_YONGYOUJINGHUA");
         this._zhenQiItem.contentField.align = "left";
         this._zhenQiItem.x = this._pointItem.x;
         this._zhenQiItem.y = this._gainItem.y + 22;
         addChild(this._zhenQiItem);
         this._line = new LineHPicF();
         this._line.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._line.x = this._pointItem.x;
         this._line.y = this._zhenQiItem.y + 25;
         addChild(this._line);
         this._promptTextArea = new TextArea2();
         this._promptTextArea.adjustContent = true;
         this._promptTextArea.setSize(this._line.width,40);
         this._promptTextArea.hasGlow = true;
         this._promptTextArea.x = this._pointItem.x;
         this._promptTextArea.y = this._line.y + 4;
         addChild(this._promptTextArea);
         this._borderSkin = new MPane_background();
         this._borderSkin.width = this._line.width;
         this._borderSkin.height = 94;
         this._borderSkin.x = this._pointItem.x;
         this._borderSkin.y = this._promptTextArea.y + this._promptTextArea.height;
         addChild(this._borderSkin);
         this._tongRenBox = new ItemCaiLiaoBox(true);
         this._tongRenBox.setSize(60,64);
         this._tongRenBox.label.text = LangUtilUI.get("UI_32");
         this._tongRenBox.setPosition(this._borderSkin.x + UIConfig.BORDER_GAP,this._borderSkin.y + UIConfig.BORDER_GAP);
         addChild(this._tongRenBox);
         this._checkBox = new MCheckBoxF();
         this._checkBox.text = LangUtil.get("EQUIP_STRENGTH_DESC_TEMPLATE_2");
         this._checkBox.textColor = 16777215;
         this._checkBox.isScale9Grid = false;
         this._checkBox.width = 96;
         this._checkBox.x = this._tongRenBox.x + 50;
         this._checkBox.y = this._borderSkin.y + this._borderSkin.height - 29;
         addChild(this._checkBox);
         this._checkBox.addEventListener(MouseEvent.CLICK,this.clickChenckBoxHandler,false,0,true);
         this._requireTextArea = new TextArea2();
         this._requireTextArea.setSize(194,48);
         this._requireTextArea.hasGlow = true;
         this._requireTextArea.x = this._checkBox.x + 17;
         this._requireTextArea.y = this._borderSkin.y + UIConfig.BORDER_GAP;
         var _loc1_:TextFormat = this._requireTextArea.textField.defaultTextFormat;
         _loc1_.leading = 4;
         this._requireTextArea.textFormat = _loc1_;
         addChild(this._requireTextArea);
         this._comboBox = new MComboBox();
         this._comboBox.enabled = false;
         this._comboBox.width = 43;
         this._comboBox.x = this._checkBox.x + this._checkBox.width;
         this._comboBox.y = this._checkBox.y;
         this._comboBox.dataProvider = new DataProvider(UIConfig.getLianXuArrByNum(9));
         addChild(this._comboBox);
         this._comboBox.addEventListener(Event.CHANGE,this.selectedTongRenHandler,false,0,true);
         this._geLabel = new MGlowLabel();
         this._geLabel.adjustContent = false;
         this._geLabel.width = 64;
         this._geLabel.color = 16777215;
         this._geLabel.setPosition(this._comboBox.x + this._comboBox.width,this._comboBox.y);
         addChild(this._geLabel);
         this._geLabel.text = CN.replaceString(LangUtil.get("COMMON_GE"),LangUtilUI.get("UI_32"));
         this._chongMaiBtn = new MButtonF();
         this._chongMaiBtn.isScale9Grid = true;
         this._chongMaiBtn.text = LangUtil.get("CHONGMAI_TITLE");
         this._chongMaiBtn.y = _height - UIConfig.BORDER_GAP - this._chongMaiBtn.height;
         this._chongMaiBtn.x = (_width - this._chongMaiBtn.width) / 2;
         addChild(this._chongMaiBtn);
         this._chongMaiBtn.addEventListener(MouseEvent.MOUSE_UP,this.chongMaiHandler,false,0,true);
      }
      
      override protected function onAddToStage(param1:Event) : void
      {
         super.onAddToStage(param1);
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.updateCell);
      }
      
      private function selectedTongRenHandler(param1:Event) : void
      {
         var _loc2_:int = JingMaiSource.getInstance().getJingMaiTongRenRatio();
         if(this._checkBox.selected)
         {
            _loc2_ = this._pointData.ratio + (this._comboBox.selectedIndex + 1) * _loc2_;
         }
         else
         {
            _loc2_ = this._pointData.ratio;
         }
         var _loc3_:String = API.dataCenter.stats.zq < this._pointData.zhenqi ? "#ff0000" : "#00ff00";
         var _loc4_:String = this._chongMaiStr.replace("A",_loc3_);
         _loc4_ = _loc4_.replace("B",this._pointData.zhenqi + "");
         _loc4_ = _loc4_.replace("C",_loc2_ + "");
         this._requireTextArea.htmlText = _loc4_;
         this.updateUserCfg();
      }
      
      private function chongMaiHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(this._pointData.pointId > JingMaiSource.getInstance().getMaiSuccessPoint(this._pointData.maiId,JingMaiSource.getInstance().maiData) + 1)
         {
            API.ui.addNotice(CN.CHONG_MAI_WINDOW_BUNENG_TIAOJI);
            return;
         }
         if(API.dataCenter.stats.zq < this._pointData.zhenqi)
         {
            API.ui.addNotice(CN.CHONG_MAI_WINDOW_SORRY_JINGHUA_BUGOU);
            return;
         }
         if(this._checkBox.selected)
         {
            if(int(this._comboBox.value) > this._tongRenBox.count)
            {
               API.ui.addNotice(CN.replaceString(CN.CHONG_MAI_WINDOW_SORRY_WUPIN_BUGOU,this._tongRenBox.itemCell.itemData.name));
               return;
            }
         }
         API.client.requestMaiExplode(this._pointData.maiId,this._pointData.pointId,this._checkBox.selected ? this._comboBox.selectedIndex + 1 : 0);
         JingMaiSource.getInstance().showChongMaiProgress(true);
         PopUpMananger.removeWindow(this);
      }
   }
}

