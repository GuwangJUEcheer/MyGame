package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.equip.ItemCaiLiaoBox;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ThroughAllMaiWindow extends UIWindow
   {
      
      private var _longZhuCell:ItemCaiLiaoBox;
      
      private var _upTextArea:TextArea2;
      
      private var _middleTextArea:TextArea2;
      
      private var _throughBtn:MButton3;
      
      private var _jingMaiSource:JingMaiSource = JingMaiSource.getInstance();
      
      private var _downTextArea:TextArea2;
      
      public function ThroughAllMaiWindow()
      {
         super(443,513);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:DisplayObject = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:MGlowLabel = null;
         var _loc8_:MGlowLabel = null;
         var _loc9_:DisplayObject = null;
         super.createChildren();
         _contentBg = new MYellow_background();
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - 32 - UIConfig.CONTENT_GAP;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.y = 32;
         addChild(_contentBg);
         _loc1_ = new MPane_background();
         _loc1_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc1_.height = 162;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + UIConfig.BORDER_GAP;
         addChild(_loc1_);
         _loc2_ = new MPane_background();
         _loc2_.width = _loc1_.width - 8;
         _loc2_.height = 101;
         _loc2_.x = _loc1_.x + 4;
         _loc2_.y = _loc1_.y + 4;
         addChild(_loc2_);
         _loc3_ = new MPane_background();
         addChild(_loc3_);
         _loc4_ = new MPane_background();
         addChild(_loc4_);
         if(this._jingMaiSource.maiData.listId == 0)
         {
            title = CN.THROUGHALLMAI_WINDOW_TITLE;
            _loc6_ = JingMaiSource.getInstance().getBaMenImage(0);
            addChild(_loc6_);
            _loc7_ = this.getLabel(UIConfig.UI_GREEN,CN.THROUGHALLMAI_WINDOW_LABEL_2);
            _loc8_ = this.getLabel(UIConfig.UI_ORANGE,CN.THROUGHALLMAI_WINDOW_LABEL_3);
            _loc9_ = JingMaiSource.getInstance().getBaMenImage(1);
            addChild(_loc9_);
         }
         else if(this._jingMaiSource.maiData.listId == 1)
         {
            title = CN.THROUGHALLMAI_WINDOW_TITLE_2;
            _loc6_ = JingMaiSource.getInstance().getBaMenImage(1);
            addChild(_loc6_);
            _loc7_ = this.getLabel(UIConfig.UI_GREEN,CN.THROUGHALLMAI_WINDOW_HUN_LABEL_2);
            _loc8_ = this.getLabel(UIConfig.UI_ORANGE,CN.THROUGHALLMAI_WINDOW_HUN_LABEL_3);
            _loc9_ = JingMaiSource.getInstance().getBaMenImage(2);
            addChild(_loc9_);
         }
         else if(this._jingMaiSource.maiData.listId == 2)
         {
            title = LangUtil.get("THROUGHALLMAI_WINDOW_TITLE_3");
            _loc6_ = JingMaiSource.getInstance().getBaMenImage(2);
            addChild(_loc6_);
            _loc7_ = this.getLabel(UIConfig.UI_GREEN,LangUtil.get("THROUGHALLMAI_WINDOW_YIN_LABEL_2"));
            _loc8_ = this.getLabel(UIConfig.UI_ORANGE,LangUtil.get("THROUGHALLMAI_WINDOW_YIN_LABEL_3"));
            _loc9_ = JingMaiSource.getInstance().getBaMenImage(3);
            addChild(_loc9_);
         }
         else
         {
            title = LangUtil.get("THROUGHALLMAI_WINDOW_TITLE_4");
            _loc6_ = JingMaiSource.getInstance().getBaMenImage(3);
            addChild(_loc6_);
            _loc7_ = this.getLabel(UIConfig.UI_GREEN,LangUtil.get("THROUGHALLMAI_WINDOW_XIAN_LABEL_2"));
            _loc8_ = this.getLabel(UIConfig.UI_ORANGE,LangUtil.get("THROUGHALLMAI_WINDOW_XIAN_LABEL_3"));
            _loc9_ = JingMaiSource.getInstance().getBaMenImage(4);
            addChild(_loc9_);
         }
         _loc6_.x = _loc2_.x + (_loc2_.width - 381) / 2;
         _loc6_.y = _loc2_.y;
         var _loc5_:MGlowLabel = this.getLabel(UIConfig.UI_ORANGE,CN.JINGMAI_SOURCE_SAY_1);
         _loc5_.adjustContent = false;
         _loc5_.width = _loc2_.width - 10;
         _loc5_.x = _loc2_.x + 10;
         _loc5_.y = _loc2_.y + _loc2_.height;
         this._upTextArea = this.getTextArea(_loc2_.x + 40,_loc5_.y + 20);
         this._upTextArea.height = 36;
         _loc7_.x = _loc1_.x;
         _loc7_.adjustContent = false;
         _loc7_.width = _loc1_.width;
         _loc7_.align = "center";
         _loc7_.y = _loc1_.y + _loc1_.height + 3;
         _loc3_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc3_.height = 211;
         _loc3_.x = _loc1_.x;
         _loc3_.y = _loc7_.y + 24;
         _loc4_.width = _loc3_.width - 8;
         _loc4_.height = 101;
         _loc4_.x = _loc3_.x + 4;
         _loc4_.y = _loc3_.y + 4;
         _loc9_.x = _loc4_.x + (_loc4_.width - 381) / 2;
         _loc9_.y = _loc4_.y;
         _loc8_.x = _loc4_.x + 10;
         _loc8_.adjustContent = false;
         _loc8_.width = _loc4_.width - 10;
         _loc8_.y = _loc4_.y + _loc4_.height;
         this._middleTextArea = this.getTextArea(_loc4_.x + 40,_loc8_.y + 20);
         this._middleTextArea.height = 84;
         this._longZhuCell = new ItemCaiLiaoBox();
         this._longZhuCell.setSize(60,64);
         this._longZhuCell.label.text = CN.THROUGHALLMAI_WINDOW_BAMEN_SHENFU;
         this._longZhuCell.setPosition(_loc3_.x + 10,_loc3_.y + _loc3_.height);
         addChild(this._longZhuCell);
         this._downTextArea = this.getTextArea(this._longZhuCell.x + 60,this._longZhuCell.y + 5);
         this._downTextArea.height = 60;
         this._throughBtn = new SkillWindowUpgradeBtnF();
         this._throughBtn.tf.text = CN.JINGMAI_PANE1_TUPO_PINGJING;
         this._throughBtn.x = _width - this._throughBtn.width - 14;
         this._throughBtn.y = _height - this._throughBtn.height - 18;
         addChild(this._throughBtn);
         this._throughBtn.addEventListener(MouseEvent.CLICK,this.throughHandler,false,0,true);
         this.initView();
      }
      
      private function initView() : void
      {
         var _loc5_:String = null;
         var _loc1_:Object = JingMaiSource.getInstance().getTroughConfig();
         var _loc2_:int = this._jingMaiSource.maiData.listId;
         var _loc3_:String = JingMaiSource.getInstance().getTroughMaiString(_loc2_ + 1);
         if(_loc2_ == 0)
         {
            _loc5_ = CN.THROUGHALLMAI_WINDOW_LI_BAMEN;
            _loc3_ += CN.THROUGHALLMAI_WINDOW_MIDDLE;
         }
         else if(_loc2_ == 1)
         {
            _loc5_ = CN.THROUGHALLMAI_WINDOW_HUN_BAMEN;
            _loc3_ += CN.THROUGHALLMAI_WINDOW_MIDDLE_2;
         }
         else if(_loc2_ == 2)
         {
            _loc5_ = LangUtil.get("THROUGHALLMAI_WINDOW_YIN_BAMEN");
            _loc3_ += LangUtil.get("THROUGHALLMAI_WINDOW_MIDDLE_3");
         }
         else
         {
            _loc5_ = LangUtil.get("THROUGHALLMAI_WINDOW_XIAN_BAMEN");
            _loc3_ += LangUtil.get("THROUGHALLMAI_WINDOW_MIDDLE_4");
         }
         this._upTextArea.htmlText = JingMaiSource.getInstance().getCurrentMaiProps(JingMaiSource.getInstance().maiData);
         this._middleTextArea.htmlText = _loc3_;
         var _loc4_:ItemData = ItemFactory.createSingleItem(_loc1_.item.id);
         this._longZhuCell.itemCell.itemData = _loc4_;
         this.updateView();
         this._downTextArea.htmlText = CN.replaceString(CN.THROUGHALLMAI_WINDOW_SAY,_loc5_,_loc1_.item.count,_loc1_.zq,_loc5_,_loc1_.prob);
         addEventListener(Event.ADDED_TO_STAGE,this.addToStageHandler,false,0,true);
      }
      
      private function throughHandler(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc2_:Object = this._jingMaiSource.getTroughConfig();
         if(API.dataCenter.stats.zq < _loc2_.zq)
         {
            API.ui.addNotice(CN.CHONG_MAI_WINDOW_SORRY_JINGHUA_BUGOU);
            return;
         }
         if(this._longZhuCell.count < _loc2_.item.count)
         {
            API.ui.addNotice(CN.replaceString(CN.FAMILLY_MANAGER_SORRY_BUGOU,StringTool.getItemString(_loc2_.item.id)));
            return;
         }
         API.client.requestMaiLevelUp();
         onCloseBtnClick(null);
      }
      
      public function updateView() : void
      {
         this._longZhuCell.itemCell.label = "" + this._longZhuCell.count;
         var _loc1_:Object = JingMaiSource.getInstance().getTroughConfig();
         if(this._longZhuCell.count < _loc1_.item.count)
         {
            this._longZhuCell.applyGrayFilter();
         }
         else
         {
            this._longZhuCell.applyGrayFilter(false);
         }
      }
      
      private function addToStageHandler(param1:Event) : void
      {
         EventManager.addEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      private function getTextArea(param1:Number, param2:Number) : TextArea2
      {
         var _loc3_:TextArea2 = new TextArea2();
         _loc3_.paddingV = 0;
         _loc3_.width = 350;
         _loc3_.hasGlow = true;
         _loc3_.x = param1;
         _loc3_.y = param2;
         addChild(_loc3_);
         return _loc3_;
      }
      
      override protected function onremoveFromStage(param1:Event) : void
      {
         super.onremoveFromStage(param1);
         EventManager.removeEventListener(EventManager.ITEM_DATAS_CHANGED,this.itemDataChangedHandler);
      }
      
      private function itemDataChangedHandler(param1:Event) : void
      {
         this.updateView();
      }
      
      private function getLabel(param1:uint, param2:String) : MGlowLabel
      {
         var _loc3_:MGlowLabel = new MGlowLabel();
         _loc3_.color = param1;
         _loc3_.text = param2;
         addChild(_loc3_);
         return _loc3_;
      }
   }
}

