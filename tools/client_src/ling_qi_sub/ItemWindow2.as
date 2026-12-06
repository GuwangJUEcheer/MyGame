package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.KeyManager;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.FudaiType;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.game.client.DataCenter;
   import com.mxw.uifl.api.IItemWindow;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MPopupMenu;
   import com.mxw.uifl.base.controls.MPromptWindow;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.MPopupMenuEvent;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.cell.ItemWindowCell;
   import com.mxw.uifl.controls.equip.EquipJinJieManager;
   import com.mxw.uifl.controls.equip.EquipManager;
   import com.mxw.uifl.controls.equip.PetQianLiTiShengWindow;
   import com.mxw.uifl.controls.familly.FamillyManager;
   import com.mxw.uifl.controls.familly.FamillyPopUpWindow;
   import com.mxw.uifl.controls.juedou.JueDouManager;
   import com.mxw.uifl.controls.kunChong.KunChongManager;
   import com.mxw.uifl.controls.mystery.MysteryManager;
   import com.mxw.uifl.controls.pet.PetManager;
   import com.mxw.uifl.controls.spousal.ProposalWindowController;
   import com.mxw.uifl.controls.success.SuccessManager;
   import com.mxw.uifl.controls.troop.UpdateHunjieWindowController;
   import com.mxw.uifl.controls.vip.VIPManager;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.StorageWindowEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.ui.Mouse;
   
   public class ItemWindow2 extends UIWindow implements IItemWindow
   {
      
      public static const rowCount:int = 6;
      
      private var tabBtnNames:Array = [LangUtil.get("ONE"),LangUtil.get("TWO"),LangUtil.get("THREE"),LangUtil.get("FOUR"),LangUtil.get("FIVE"),LangUtil.get("SIX"),LangUtil.get("SEVEN"),LangUtil.get("EIGHT"),LangUtil.get("NINE")];
      
      public var clearPack:MButton3;
      
      public var coinBtn:Sprite;
      
      private var _bandMoney:Number;
      
      public var beanBg:Sprite;
      
      public var cellCountTf:MLabel;
      
      private var curContainer:Sprite;
      
      public var yaoDianBtn:MButton3;
      
      private var downCell:ItemWindowCell;
      
      public var beanBtn1:Sprite;
      
      private var popupMenu:MPopupMenu;
      
      public var cellBackground:Sprite;
      
      public var cangKuBtn:MButton3;
      
      private var payBtn:ProgramButton;
      
      private var cellContainer:Sprite;
      
      public var itemCellContainerBg:Sprite;
      
      private var dragModel:DragManager;
      
      private var tabBtnArr:Array;
      
      public var viewStallBtn:MButton3;
      
      public var viewStallListBtn:MButton3;
      
      private var hgap:int = 1;
      
      private var _goldCoin:Number;
      
      private var menuNameArr:Array = [];
      
      public var cashMoneyLable:MLabel;
      
      private var activeBtn:MButton3;
      
      private var lastClickTime:int;
      
      public var isCharge:Boolean;
      
      private var totalItem:int;
      
      public var destroyWindow:DestroyWindow;
      
      public var curCellData:Object;
      
      private var _itemsLen:int;
      
      private var curType:int;
      
      public var beanBtn:Sprite;
      
      public var mysteryBtn:MButton3;
      
      private var cellArr:Array;
      
      private var vgap:int = 1;
      
      private var useAll:Boolean;
      
      private var cellContainerArr:Array;
      
      public var cashMoneyTf:MLabel;
      
      public var game_coinLable:MLabel;
      
      private var isShowPopupMenu:Boolean;
      
      private var data:*;
      
      public var coinBg:Sprite;
      
      public var splitWindow:SplitWindow;
      
      public var beanBg1:Sprite;
      
      public var bandMoneTf:MLabel;
      
      private var curCell:Object;
      
      private var totalCell:int;
      
      public var coinTf:MLabel;
      
      public var twoPasswordBtn:MButton3;
      
      private var _i:int;
      
      private var _j:int;
      
      public var line:Sprite;
      
      public var bandMoneyLable:MLabel;
      
      private var curBtn:MButton3;
      
      public function ItemWindow2()
      {
         super(644,476);
         dats = [];
         this.init();
         this.initTextField();
         this.setMouseEvent();
         this.initCellCount(100);
      }
      
      public function useRongHunLingZhuWindow() : void
      {
         var _loc1_:String = null;
         if(PetManager.getInstance().showUseWindow)
         {
            _loc1_ = LangUtil.get("PET_RONGHUN_ITEM_TIP");
            MDialog.showCheckBoxDialog(_loc1_,false,this.sureItem,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureItem(true);
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.dragModel.dragData != null && !UIConfig.isEnableMove)
         {
            this.dragModel.removeDragDataProxy();
         }
         this.removeDataAll();
         super.onCloseBtnClick(null);
      }
      
      private function dispatchEventUseItemPet(param1:int) : void
      {
         if(param1 == MDialog.OK)
         {
            API.petHandler.petPutOnEquip(this.curCellData);
         }
      }
      
      private function petPutOnEquip() : void
      {
         var _loc1_:MDialog = null;
         if(ItemType.isItemAZhuangBei(this.curCellData.id) && (this.curCellData.aptitude == CocoEquip.APTITUDE_GREEN || this.curCellData.aptitude == CocoEquip.APTITUDE_PURPLE) && Boolean(this.curCellData.canTrade))
         {
            _loc1_ = MDialog.showMessageDialog(CN.PEIDAI_BANGDING,stage,this.dispatchEventUseItemPet,true,MDialog.OK | MDialog.CANCEL,16777215,false);
         }
         else
         {
            API.petHandler.petPutOnEquip(this.curCellData);
         }
      }
      
      public function updateDisplayList() : void
      {
         this.setButtonVisible(true);
      }
      
      private function init() : void
      {
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = 632;
         this.cellBackground.height = 431;
         addChild(this.cellBackground);
         this.itemCellContainerBg = new MPane_background();
         this.itemCellContainerBg.x = 11;
         this.itemCellContainerBg.y = 65;
         this.itemCellContainerBg.width = 622;
         this.itemCellContainerBg.height = 294;
         addChild(this.itemCellContainerBg);
         this.dragModel = DragManager.getInstance();
         this.activeBtn = new MTabButtonF();
         this.activeBtn.x = 57;
         this.activeBtn.y = 45;
         this.activeBtn.text = CN.ITMEWINDOW2_WANT;
         this.activeBtn.width = UIConfig.btn_width_two;
         this.line = new LineHPicF();
         this.line.x = 11;
         this.line.y = 389;
         this.line.width = 622;
         addChild(this.line);
         this.coinBg = new MTextInput_background();
         this.coinBg.x = 102;
         this.coinBg.y = 396;
         this.coinBg.width = 124;
         this.coinBg.height = 21;
         addChild(this.coinBg);
         this.beanBg = new MTextInput_background();
         this.beanBg.x = 102;
         this.beanBg.y = 420;
         this.beanBg.width = 124;
         this.beanBg.height = 21;
         addChild(this.beanBg);
         this.beanBg1 = new MTextInput_background();
         this.beanBg1.x = 102;
         this.beanBg1.y = 444;
         this.beanBg1.width = 124;
         this.beanBg1.height = 21;
         addChild(this.beanBg1);
         this.coinBtn = new MIconGoldCoinF();
         this.coinBtn.x = 105;
         this.coinBtn.y = 398;
         addChild(this.coinBtn);
         this.beanBtn = new MIconGoldYuanBaoF();
         this.beanBtn.x = 105;
         this.beanBtn.y = 424;
         addChild(this.beanBtn);
         this.beanBtn1 = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this.beanBtn1.x = 105;
         this.beanBtn1.y = 448;
         addChild(this.beanBtn1);
         this.cellContainer = new Sprite();
         this.cellContainer.x = 11;
         this.cellContainer.y = 65;
         this.addChild(this.cellContainer);
         this.cangKuBtn = new MButtonF();
         this.cangKuBtn.isScale9Grid = false;
         this.cangKuBtn.x = _width - this.cangKuBtn.width - 18;
         this.cangKuBtn.y = 395;
         this.cangKuBtn.visible = false;
         this.cangKuBtn.width = UIConfig.btn_width_four;
         this.cangKuBtn.text = LangUtil.get("ITEM_WINDOW_2_CANGKU");
         addChild(this.cangKuBtn);
         this.cangKuBtn.addEventListener(MouseEvent.CLICK,this.openCangKuHandler);
         this.yaoDianBtn = new MButtonF();
         this.yaoDianBtn.isScale9Grid = false;
         this.yaoDianBtn.x = this.cangKuBtn.x;
         this.yaoDianBtn.y = this.cangKuBtn.y + this.cangKuBtn.height + 2;
         this.yaoDianBtn.visible = false;
         this.yaoDianBtn.width = UIConfig.btn_width_four;
         this.yaoDianBtn.text = LangUtil.get("ITEM_WINDOW_2_YAODIAN");
         addChild(this.yaoDianBtn);
         this.yaoDianBtn.addEventListener(MouseEvent.CLICK,this.openYaoDianHandler);
         this.mysteryBtn = new MButtonF();
         this.mysteryBtn.isScale9Grid = false;
         this.mysteryBtn.x = this.yaoDianBtn.x;
         this.mysteryBtn.y = this.yaoDianBtn.y + this.yaoDianBtn.height + 2;
         this.mysteryBtn.width = UIConfig.btn_width_four;
         this.mysteryBtn.text = LangUtil.get("MYSTERY_WINDOW_TITLE");
         this.mysteryBtn.visible = !SwitchController.MYSTERYSHOP_OFF;
         addChild(this.mysteryBtn);
         this.mysteryBtn.addEventListener(MouseEvent.CLICK,this.openMysteryHandler);
         isDestroy = false;
      }
      
      public function get goldCoin() : Number
      {
         return this._goldCoin;
      }
      
      public function setCashMoney(param1:Number) : void
      {
         param1 = param1 < 0 ? 0 : param1;
         this.cashMoneyTf.text = BaseUtil.formatNumber(param1);
      }
      
      private function setCellItem(param1:int) : void
      {
         this.curType = param1;
         this.setItemCellData();
      }
      
      public function updateData() : void
      {
         if(!isDatReady())
         {
            return;
         }
         this.setItemCellData();
      }
      
      public function setSingleData(param1:Object) : void
      {
         var _loc3_:int = 0;
         if(!isDatReady())
         {
            return;
         }
         this.showCellCount();
         var _loc2_:ItemData = param1 as ItemData;
         if(this.curType + 1 != Math.ceil(_loc2_.position / 100))
         {
            return;
         }
         if(_loc2_.position > 0)
         {
            _loc3_ = _loc2_.position % 100;
            _loc3_ = _loc3_ == 0 ? 29 : _loc3_ - 1;
            this.cellArr[_loc3_].setCellValue(param1);
         }
         if(_loc2_.id == StringTool.getmapmoveInfo().itemid)
         {
            if(API.ui.content.remitMapWindow)
            {
               API.ui.content.remitMapWindow.setCashMoneyBtnEnabled();
            }
         }
      }
      
      private function showBuyVIPConfirmWindow(param1:String) : void
      {
         var text:String;
         var upSkin:MButton_up;
         var npcid:int = 0;
         var buyFunction:Function = null;
         var window:FamillyPopUpWindow = null;
         var type:String = param1;
         if(type == LangUtil.get("ITEM_WINDOW_2_CANGKU"))
         {
            if(DataCenter.getInstance().cashMoney < 2)
            {
               buyFunction = function():void
               {
                  API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
               };
            }
            else
            {
               buyFunction = function():void
               {
                  API.client.requestVip_openStoreByYuanBao();
               };
            }
         }
         else if(DataCenter.getInstance().cashMoney < 2)
         {
            buyFunction = function():void
            {
               API.ui.addNotice(LangUtil.get("SORRY_DEFICIENCY_COIN"));
            };
         }
         else
         {
            buyFunction = function():void
            {
               API.client.requestVip_openMedicineByYuanBao();
            };
         }
         text = CN.replaceString(LangUtil.get("OPEN_VIP_CONFIRM_WINDOW_TEXT"),type);
         window = FamillyPopUpWindow.popUpWindow(text,null,buyFunction,LangUtil.get("COMMON_BEGIN"),null,LangUtil.get("COMMON_BEGIN"));
         window.closeBtnVisible = true;
         window._cancelBtn.visible = false;
         window.windowWidth = 360;
         window.title = LangUtil.get("OPEN_VIP_CONFIRM_WINDOW_TITTLE") + type;
         this.payBtn = new ProgramButton();
         upSkin = new MButton_up();
         upSkin.width = UIConfig.btn_width_two;
         this.payBtn.setSkins(upSkin,null);
         this.payBtn.addEventListener(MouseEvent.CLICK,this.onClickCZ,false,0,true);
         window.addChild(this.payBtn);
         this.payBtn.text = LangUtil.get("CASH_SHOP_PAY");
         this.payBtn.isScale9Grid = false;
         this.payBtn.enabled = Config.getCZEnabled();
         this.payBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
         this.payBtn.x = 285;
         this.payBtn.y = 100;
      }
      
      private function onItemClick(param1:MSpriteEvent) : void
      {
         var _loc5_:StorageWindowEvent = null;
         var _loc6_:TradeWindowEvent = null;
         var _loc7_:Array = null;
         if(this.isShowPopupMenu)
         {
            return;
         }
         var _loc2_:int = this.cellArr.indexOf(param1.currentTarget);
         var _loc3_:int = this.curType * 100 + _loc2_ + 1;
         var _loc4_:ItemData = param1.target.getCellValue();
         if(UIConfig.isDropItem && Boolean(param1.target.getCellValue()))
         {
            UIConfig.dropValidateFun(param1.target.getCellValue());
            return;
         }
         if(UIConfig.isSaleItem)
         {
            UIConfig.saleValidateFun(param1.target.getCellValue());
            return;
         }
         if(UIConfig.isSaveOrTakeItem && Boolean(_loc4_))
         {
            _loc5_ = new StorageWindowEvent(StorageWindowEvent.ITEM_SAVE);
            _loc5_.src = _loc3_;
            _loc5_.dst = 0;
            EventManager.dispatchEvent(_loc5_);
            return;
         }
         if(UIConfig.isShangjiaItem && Boolean(_loc4_))
         {
            _loc6_ = new TradeWindowEvent(TradeWindowEvent.ITEM_DRAG);
            _loc6_.src = _loc3_;
            _loc6_.dst = 0;
            EventManager.dispatchEvent(_loc6_);
            return;
         }
         if(UIConfig.isEnableMove)
         {
            UIConfig.isEnableMove = false;
            Mouse.show();
            return;
         }
         if(this.setHunjieItemData(_loc4_))
         {
            return;
         }
         if(this.dragModel.dragData == null && Boolean(_loc4_))
         {
            if(KeyManager.getInstance().isDown(KeyCode.KEY_CONTROL))
            {
               API.ui.content.chatPane.insertShowItem(param1.target.getCellValue());
            }
            else
            {
               _loc7_ = this.getItemMenu(_loc4_);
               _loc7_ = this.filtrateItemMenu(_loc7_,_loc4_);
               this.popupMenu = new MPopupMenu(_loc7_);
               this.popupMenu.x = param1.target.x + 20 + this.itemCellContainerBg.x;
               this.popupMenu.y = param1.target.y + 20 + this.itemCellContainerBg.y;
               addChild(this.popupMenu);
               this.curCellData = param1.target.getCellValue();
               this.curCell = param1.target;
               this.popupMenu.addEventListener(MPopupMenuEvent.UI_MENU_ITEM_CLICK,this.onClickPopupMenu);
            }
         }
      }
      
      override public function initWindow() : void
      {
      }
      
      public function removeTransparentSprite() : void
      {
      }
      
      private function filtrateItemMenu(param1:Array, param2:ItemData) : Array
      {
         var _loc3_:int = 0;
         if(ItemType.isItemALingQi(param2.id) && param1.indexOf("副灵器") == -1)
         {
            param1.splice(1,0,"副灵器");
         }
         if(int(String(param2.id).substr(0,3)) == ItemType.KunChong)
         {
            _loc3_ = param1.indexOf(LangUtil.get("MENU_BAOSHIXIANGQIAN"));
            if(_loc3_ != -1)
            {
               param1.splice(_loc3_,1);
            }
         }
         if(param2.count == 1)
         {
            param1.splice(param1.indexOf(CN.MENU_CHAIFEN),1);
         }
         if(param2.useAll != 1)
         {
            _loc3_ = param1.indexOf(CN.MENU_USEALL);
            if(_loc3_ != -1)
            {
               param1.splice(_loc3_,1);
            }
         }
         if(ItemType.isItemAPlayerZhuangBei(param2.id) && ItemType.isItemAShiZhuang(param2.id))
         {
            param1.splice(param1.indexOf(CN.MENU_BAOSHIXIANGQIAN),1);
         }
         if(ItemType.isItemAPlayerZhuangBei(param2.id))
         {
            if(ItemFactory.isItemAYuLian(param2.id))
            {
               param1.splice(param1.indexOf(CN.MENU_BAOSHIXIANGQIAN),1);
               param1.splice(param1.indexOf(CN.MENU_POSUIXIUFU),1);
               param1.splice(param1.indexOf(CN.MENU_QIANGHUA),1);
            }
            else if(ItemFactory.isItemAHuiZhang(param2.id))
            {
               param1.splice(param1.indexOf(CN.MENU_BAOSHIXIANGQIAN),1);
               param1.splice(param1.indexOf(CN.MENU_POSUIXIUFU),1);
               param1.splice(param1.indexOf(CN.MENU_SHENGJIE),1);
               param1.splice(param1.indexOf(CN.MENU_XIANGQIANGOUYU),1);
            }
            else
            {
               if(param2.crashTime == 0)
               {
                  param1.splice(param1.indexOf(CN.MENU_POSUIXIUFU),1);
               }
               else if(param1.indexOf(CN.MENU_BAOSHIXIANGQIAN) != -1)
               {
                  param1.splice(param1.indexOf(CN.MENU_BAOSHIXIANGQIAN),1);
               }
               param1.splice(param1.indexOf(CN.MENU_SHENGJIE),1);
               param1.splice(param1.indexOf(CN.MENU_XIANGQIANGOUYU),1);
            }
         }
         if(ItemType.isItemABaoShi(param2.id) || ItemType.isItemJiNengCanJuan(param2.id) || ItemType.isItemLiBao(param2.id) || ItemType.isItemAHunJie(param2.id))
         {
            if(!param2.canTrade)
            {
               param1.splice(param1.indexOf(CN.MENU_BANGDING),1);
            }
            if(ItemType.isItemABaoShi(param2.id) && !ItemFactory.isItemAGouYu(param2.id))
            {
               param1.splice(param1.indexOf(CN.MENU_CHONGZHI),1);
            }
         }
         if(ItemType.isItemALingQi(param2.id))
         {
            if(this.isKaiGuang(param2))
            {
               param1.splice(param1.indexOf(CN.MENU_KAIGUANG),1);
            }
            if(this.isLingHua(param2))
            {
               param1.splice(param1.indexOf(CN.MENU_LINGHUA),1);
            }
            else
            {
               param1.splice(param1.indexOf(CN.MENU_XILIAN),1);
            }
         }
         if(ItemType.isItemARenJu(param2.id) && this.isRenJuKaiGuang(param2))
         {
            _loc3_ = param1.indexOf(CN.MENU_KAIGUANG);
            if(_loc3_ != -1)
            {
               param1.splice(_loc3_,1);
            }
         }
         if(UIConfig.isShowKuaiSuShengJieMenu)
         {
            if(ItemType.isItemAPlayerZhuangBei(param2.id) && !ItemType.isItemAShiZhuang(param2.id) && !ItemFactory.isItemAYuLian(param2.id) && !ItemFactory.isItemAHuiZhang(param2.id) || ItemType.isItemAPetZhuangBei(param2.id))
            {
               if(param1.indexOf(CN.MENU_KUAISUJINJIE) != -1)
               {
                  param1.splice(param1.indexOf(CN.MENU_KUAISUJINJIE),1);
               }
               if(param2.hasOwnProperty("stage") && param2.stage >= EquipJinJieManager.JIESHU && param2.stage <= EquipJinJieManager.JIESHU + 5)
               {
                  param1.push(CN.MENU_KUAISUJINJIE);
               }
            }
         }
         return param1;
      }
      
      private function getItemMenu(param1:ItemData) : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         if(ItemType.isItemAShenQi(param1.id))
         {
            return [CN.MENU_PEIDAI,CN.MENU_YIDONG,CN.MENU_XIAOHUI,CN.MENU_FADAOLIAOTIANKUANG];
         }
         if(ItemType.isItemARenJu(param1.id))
         {
            return [CN.MENU_PEIDAI,CN.MENU_YIDONG,CN.MENU_CHAIFEN,CN.MENU_XIAOHUI,CN.MENU_FADAOLIAOTIANKUANG,CN.MENU_KAIGUANG];
         }
         _loc2_ = ItemType.getTypeFromId(param1.id) - 1;
         _loc3_ = CN.menuArr[_loc2_];
         if(!_loc3_)
         {
            return [CN.MENU_YIDONG,CN.MENU_CHAIFEN,CN.MENU_XIAOHUI,CN.MENU_FADAOLIAOTIANKUANG];
         }
         return _loc3_.concat();
      }
      
      public function destroyItem(param1:Object) : void
      {
         var _loc3_:ItemEvent = null;
         var _loc4_:StorageWindowEvent = null;
         var _loc2_:int = ItemType.getTypeFromId(param1.id);
         switch(_loc2_)
         {
            case ItemType.JiNengShuPlayer:
            case ItemType.JiNengShuPet:
            case ItemType.JiNengCanJuanPlayer:
            case ItemType.JiNengCanJuanPet:
            case ItemType.LiBao:
            case ItemType.BaoShi:
            case ItemType.SheLiZi:
            case ItemType.TeShuWuPin:
            case ItemType.FuZhuWuPin:
            case ItemType.CaiLiao:
            case ItemType.HunJie:
            case ItemType.LIngQi:
            case ItemType.RenJu:
               this.showDestroyWindow(param1);
               return;
            default:
               if(_loc2_ == ItemType.ZhuangBeiPlayer || _loc2_ == ItemType.ZhuangBeiPet)
               {
                  if(API.dataCenter.curEquipStage <= param1.stage || param1.strengthLevel > 0 || param1.inlayList.length > 0 || param1.aptitude == 4 || ItemType.isItemAShiZhuang(param1.id) || ItemType.isItemAPetShiZhuang(param1.id) || ItemFactory.isItemAYuLian(param1.id) || ItemFactory.isItemAHuiZhang(param1.id))
                  {
                     this.showDestroyWindow(param1);
                     return;
                  }
               }
               if(UIConfig.isDestoryItem)
               {
                  _loc3_ = new ItemEvent(ItemEvent.ITEM_DROP);
                  _loc3_.category = 0;
                  _loc3_.src = param1.position;
                  _loc3_.dropCount = param1.count;
                  EventManager.dispatchEvent(_loc3_);
               }
               else
               {
                  _loc4_ = new StorageWindowEvent(StorageWindowEvent.ITEM_DROP);
                  _loc4_.src = param1.position;
                  EventManager.dispatchEvent(_loc4_);
               }
               return;
         }
      }
      
      private function onEventFrame(param1:Event) : void
      {
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         if(this._i < this._itemsLen)
         {
            _loc2_ = this.data.groups[this.curType].items;
            _loc3_ = _loc2_[this._i];
            if(_loc3_.position > 0)
            {
               _loc4_ = _loc3_.position % 100;
               _loc4_ = _loc4_ == 0 ? 29 : _loc4_ - 1;
               this.cellArr[_loc4_].setCellValue(_loc3_);
            }
            ++this._i;
         }
         else
         {
            this.removeEventListener(Event.ENTER_FRAME,this.onEventFrame);
         }
      }
      
      public function setCoolDownEffect(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:ItemWindowCell = null;
         for each(_loc4_ in this.cellArr)
         {
            if(_loc4_.value && _loc4_.value.id == param1)
            {
               _loc4_.showCoolDown(param2,param3);
            }
         }
      }
      
      public function onClickCZ(param1:MouseEvent) : void
      {
         Config.WentToParamUrl(Config.ChargeUrl,"_blank");
      }
      
      private function mouseClickTwoPassword(param1:MouseEvent) : void
      {
         if(!UIConfig.isEnableDrag)
         {
            return;
         }
         API.client.requestSecondLevelPassword_queryFirstTime();
      }
      
      private function removeTabBtn() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.tabBtnArr)
         {
            _loc1_ = int(this.tabBtnArr.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               removeChild(this.tabBtnArr[_loc2_]);
               this.tabBtnArr[_loc2_] = null;
               _loc2_++;
            }
         }
      }
      
      private function onClickPopupMenu(param1:MPopupMenuEvent) : void
      {
         switch(param1.itemText)
         {
            case CN.MENU_PEIDAI:
               this.useAll = false;
               this.useItem();
               break;
            case CN.MENU_CHONGWUPEIDAI:
               this.petPutOnEquip();
               break;
            case "副灵器":
               API.client.requestLingQiFaceList();
               break;
            case CN.MENU_YIDONG:
               this.moveItem();
               break;
            case CN.MENU_SHIYONG:
               this.useAll = false;
               this.useItem();
               break;
            case CN.MENU_USEALL:
               this.useAll = true;
               this.useItem();
               break;
            case CN.MENU_CHAIFEN:
               this.splitItem();
               break;
            case CN.MENU_XIAOHUI:
               UIConfig.isDestoryItem = true;
               this.destroyItem(this.curCellData);
               break;
            case CN.MENU_BAOSHIXIANGQIAN:
               API.ui.content.showStoneCarryWindow(this.curCellData);
               break;
            case CN.MENU_HECHENG:
               if(ItemType.isItemJiNengCanJuan(this.curCellData.id))
               {
                  API.ui.content.showCanJuanHeChengWindowWithData(this.curCellData);
                  break;
               }
               if(ItemType.isItemHuiZhangShi(this.curCellData.id))
               {
                  API.ui.content.showBeastBadgeCreateWindowWithData(0,this.curCellData);
                  break;
               }
               if(ItemType.isItemABaoShi(this.curCellData.id) && ItemFactory.isItemAGouYu(this.curCellData.id))
               {
                  API.ui.content.showYuLianJinJieWindow(1,this.curCellData);
                  break;
               }
               API.ui.content.showStoneWindowWithData(this.curCellData);
               break;
            case CN.MENU_BANGDING:
               API.client.requestBindItem(this.curCellData.position);
               break;
            case CN.MENU_POSUIXIUFU:
               API.ui.content.showEquipRepairWindow(0,this.curCellData);
               break;
            case CN.MENU_FADAOLIAOTIANKUANG:
               API.ui.content.chatPane.insertShowItem(this.curCellData);
               break;
            case CN.MENU_QIANGHUA:
               if(int(String(this.curCellData.id).substr(0,3)) == ItemType.KunChong)
               {
                  KunChongManager.getInstance().showStrengthView(this.curCellData);
                  break;
               }
               if(ItemFactory.isItemAHuiZhang(this.curCellData.id))
               {
                  API.ui.content.showBeastBadgeCreateWindowWithData(1,this.curCellData);
                  break;
               }
               API.ui.content.showEquipStrengthWindowWithData(0,this.curCellData);
               break;
            case CN.MENU_SHENGJIE:
               API.ui.content.showYuLianJinJieWindow(0,this.curCellData);
               break;
            case CN.MENU_CHONGZHI:
               API.ui.content.showYuLianJinJieWindow(2,this.curCellData);
               break;
            case CN.MENU_XIANGQIANGOUYU:
               API.ui.content.showGouYuCarryWindow(this.curCellData);
               break;
            case CN.MENU_KAIGUANG:
               if(ItemType.isItemARenJu(this.curCellData.id))
               {
                  API.ui.content.showRenJuKaiGuangWindow(this.curCellData);
               }
               else
               {
                  API.ui.content.showKaiGuangWindow(this.curCellData);
               }
               break;
            case CN.MENU_LINGHUA:
               API.ui.content.showLingHuaWindow(this.curCellData);
               break;
            case CN.MENU_XILIAN:
               API.ui.content.showXiLianWindow(this.curCellData);
               break;
            case CN.MENU_KUAISUJINJIE:
               API.ui.content.showKuiSuShengJie(this.curCellData);
         }
         this.popupMenu = null;
      }
      
      override protected function onDatReady() : void
      {
         addChild(this.activeBtn);
         this.setData();
      }
      
      private function onItemDoubleClick(param1:MSpriteEvent) : void
      {
         var _loc3_:Array = null;
         var _loc4_:StorageWindowEvent = null;
         var _loc2_:ItemData = param1.target.getCellValue();
         this.curCellData = _loc2_;
         if(UIConfig.isEnableDrag && Boolean(param1.target.getCellValue()))
         {
            if(UIConfig.isSaleItem)
            {
               UIConfig.saleValidateFun(param1.target.getCellValue());
               return;
            }
            if((UIConfig.isSaveOrTakeItem || this.canDoubleClickSave()) && Boolean(_loc2_))
            {
               _loc4_ = new StorageWindowEvent(StorageWindowEvent.ITEM_SAVE);
               _loc4_.src = this.curCellData.position;
               _loc4_.dst = 0;
               EventManager.dispatchEvent(_loc4_);
               return;
            }
            if(ItemType.isItemAPetZhuangBei(_loc2_.id))
            {
               this.petPutOnEquip();
               return;
            }
            if(!Config.FORBID_XIAOFEI)
            {
               if(this.setChoujinagData())
               {
                  return;
               }
            }
            if(this.setHunjieItemData(_loc2_))
            {
               return;
            }
            _loc3_ = this.getItemMenu(_loc2_);
            if(_loc3_.indexOf(CN.MENU_SHIYONG) != -1 || _loc3_.indexOf(CN.MENU_PEIDAI) != -1 || _loc3_.indexOf(CN.MENU_CHONGWUPEIDAI) != -1)
            {
               this.useAll = false;
               this.useItem();
            }
            else
            {
               API.ui.addNotice(CN.BUNENG_SHIYONG);
            }
         }
      }
      
      public function setData() : void
      {
         if(!isDatReady())
         {
            return;
         }
         if(API.dataCenter.commonSlots <= 0)
         {
            API.dataCenter.resetItemFrameSlotNum(96);
         }
         if(UIConfig._isDataItemWindow)
         {
            this.data = ItemFactory.createInitItems(API.dataCenter.cocoNuts,API.dataCenter.bandMoney,API.dataCenter.commonSlots,API.dataCenter.commonItems);
         }
         this.totalCell = API.dataCenter.commonSlots;
         if(UIConfig._isDataItemWindow)
         {
            this.totalItem = this.data.itemCount;
         }
         this.createTabBtn();
         this.setGoldCoin(API.dataCenter.cocoNuts);
         this.setCashMoney(API.dataCenter.cashMoney);
         this.setBandMoney(API.dataCenter.bandMoney);
         this.curType = 0;
         if(UIConfig._isDataItemWindow)
         {
            this.showCellCount();
            this.setItemCellData();
         }
      }
      
      private function useItem() : void
      {
         var _loc1_:ItemEvent = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc5_:MDialog = null;
         if(JueDouManager.getInstance().isJueDouZhong())
         {
            return;
         }
         if(this.curCellData.id == StringTool.getMengHuanLingZhuId())
         {
            if(PetManager.getInstance().showUseWindow)
            {
               this.useRongHunLingZhuWindow();
               return;
            }
         }
         if(StringTool.isFuDaiLeiItemByID(this.curCellData.id))
         {
            SuccessManager.getInstance().currItemID = this.curCellData.id;
            _loc1_ = new ItemEvent(ItemEvent.USE_FUDAI);
            _loc1_.position = this.curCellData.position;
            EventManager.dispatchEvent(_loc1_);
            return;
         }
         if(this.curCellData.id == StringTool.getMengHuanFuId())
         {
            API.ui.content.showMengHuanPropRestWindow(this.curCellData);
            return;
         }
         if(ItemType.isItemAQianLiFu(this.curCellData.id))
         {
            PetQianLiTiShengWindow.useAllNext = this.useAll;
            EquipManager.getInstance().tiShengPetQianLi(this.curCellData);
            return;
         }
         if(ItemType.isItemABaiLianItem(this.curCellData.id))
         {
            API.ui.content.showEquipBaiLianWindow();
            return;
         }
         if(ItemType.isItemCanDaZao(this.curCellData.id))
         {
            API.ui.content.showYellowEquipLianZhiWindow(0);
            return;
         }
         if(ItemType.isItemCanJingLian(this.curCellData.id))
         {
            API.ui.content.showYellowEquipLianZhiWindow(1);
            return;
         }
         if(ItemType.isItemLiBao(this.curCellData.id))
         {
            if(StringTool.isPreviewLibao(this.curCellData.id))
            {
               if(StringTool.isPreviewLibaoType(this.curCellData.id))
               {
                  this.isCharge = false;
                  API.ui.content.showSelectGiftWindow(this.curCellData,false);
               }
               else if(StringTool.isPreviewFufeiType(this.curCellData.id))
               {
                  if(Config.FORBID_XIAOFEI)
                  {
                     API.ui.addNotice(CN.ZAN_SHI_WEI_KAI_FANG);
                  }
                  else
                  {
                     this.isCharge = true;
                     API.ui.content.showSelectGiftWindow(this.curCellData,true);
                  }
               }
               else
               {
                  API.ui.content.showChoiceLibaoWindow();
               }
               return;
            }
         }
         if(ItemType.isItemJiNengShuPet(this.curCellData.id))
         {
            MPromptWindow.popupStudyPetSkillWindow(this.curCellData.id,this.okUseJiNengShuPet);
            return;
         }
         if(ItemType.isItemTeShuWuPin(this.curCellData.id))
         {
            if(!Config.FORBID_XIAOFEI)
            {
               if(this.setChoujinagData())
               {
                  return;
               }
            }
         }
         if(ItemType.isTeshuItemRenwujuanzhou(this.curCellData.id))
         {
            _loc2_ = StringTool.getRenwuJuanzhouMapId(this.curCellData.id);
            if(API.map.data.id != _loc2_)
            {
               API.ui.qusetClickText(1,_loc2_);
               return;
            }
         }
         if(ItemType.isTeshuBossjuanzhou(this.curCellData.id))
         {
            _loc2_ = StringTool.getRenwuJuanzhouMapId(this.curCellData.id);
            if(API.map.data.id != _loc2_)
            {
               API.ui.qusetClickText(1,_loc2_);
            }
            else
            {
               UIConfig.isUseBossJuanzhou = true;
               EquipManager.getInstance().showLoadingBar("",this.requestUseItme,2000);
            }
            return;
         }
         if(ItemType.isItemTeShuWuPin(this.curCellData.id) && StringTool.isPreviewLibaoTypeWuxing(this.curCellData.id))
         {
            API.petHandler.onResetPetSkill(this.curCellData);
            return;
         }
         if(API.dataCenter.stats.level < this.curCellData.reqLevel)
         {
            _loc3_ = ItemType.getTypeFromId(this.curCellData.id);
            _loc4_ = "";
            switch(_loc3_)
            {
               case ItemType.ZhuangBeiPlayer:
               case ItemType.ZhuangBeiPet:
                  _loc4_ = CN.LEVEL_BUNENG_PEIDAI;
                  break;
               default:
                  _loc4_ = CN.LEVEL_BUNENG_SHIYONG;
            }
            API.ui.addNotice(_loc4_,CN.COLOR_MID_ERR);
            return;
         }
         if(FamillyManager.getInstance().isATanHeLing(this.curCellData.id))
         {
            FamillyManager.getInstance().tanHeZuZhang(this.curCellData);
            return;
         }
         if(ItemType.isItemAZhuangBei(this.curCellData.id) && (this.curCellData.aptitude == CocoEquip.APTITUDE_GREEN || this.curCellData.aptitude == CocoEquip.APTITUDE_PURPLE) && this.curCellData.canTrade && int(String(this.curCellData.id).substr(0,3)) != ItemType.KunChong)
         {
            _loc5_ = MDialog.showMessageDialog(CN.PEIDAI_BANGDING,stage,this.dispatchEventUseItem,true,MDialog.OK | MDialog.CANCEL,16777215,false);
         }
         else
         {
            _loc1_ = new ItemEvent(ItemEvent.USE);
            _loc1_.data = this.curCellData;
            _loc1_.useAll = this.useAll;
            EventManager.dispatchEvent(_loc1_);
         }
         if(ItemType.isItemAPlayerZhuangBei(this.curCellData.id))
         {
            API.ui.content.removeEquipMessageTipPane2(MessageTipPane2.TYPE_GET_EQUIP,this.curCellData.position);
         }
      }
      
      public function showCellCount() : void
      {
         var _loc1_:int = int(API.dataCenter.commonItems.length);
         this.cellCountTf.text = "" + _loc1_ + "/" + this.totalCell;
         this.updateWindowTitle(_loc1_);
      }
      
      private function updateWindowTitle(param1:int) : void
      {
         title = CN.KEYBOARD_SHORTCUT_KEY_BAG + "(" + param1 + "/" + this.totalCell + ")";
      }
      
      public function setBandMoney(param1:Number) : void
      {
         param1 = param1 < 0 ? 0 : param1;
         this._bandMoney = param1;
         this.bandMoneTf.text = BaseUtil.formatNumber(param1);
      }
      
      private function okUseJiNengShuPet() : void
      {
         var _loc1_:ItemEvent = new ItemEvent(ItemEvent.USE);
         _loc1_.data = this.curCellData;
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function onItemOut(param1:MSpriteEvent) : void
      {
         this.isShowPopupMenu = false;
         if(this.downCell)
         {
            this.downCell.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         }
      }
      
      public function checkIsFitMe() : void
      {
         var _loc1_:ItemWindowCell = null;
         for each(_loc1_ in this.cellArr)
         {
            if(_loc1_.value)
            {
               _loc1_.checkIsFitMe();
            }
         }
      }
      
      public function addSlotsCount(param1:int) : void
      {
         this.data = null;
         this.data = ItemFactory.createInitItems(this._goldCoin,this._bandMoney,param1,API.dataCenter.commonItems);
         if(isDatReady())
         {
            this.setData();
         }
      }
      
      private function canDoubleClickSave() : Boolean
      {
         var _loc1_:Boolean = false;
         if(Config.openDoubleClickSave && Boolean(API.ui.content.storageWindow))
         {
            _loc1_ = true;
         }
         return _loc1_;
      }
      
      private function splitItem() : void
      {
         this.splitWindow.setTitle(CN.ITEM_CHAIFEN);
         this.splitWindow.setData(this.curCellData);
         PopUpMananger.centerWindow(this.splitWindow,true);
      }
      
      private function isKaiGuang(param1:ItemData) : Boolean
      {
         if(param1.hasOwnProperty("specialAttrList"))
         {
            if(Boolean(param1.specialAttrList) && param1.specialAttrList.length > 0)
            {
               return true;
            }
         }
         return false;
      }
      
      private function isRenJuKaiGuang(param1:ItemData) : Boolean
      {
         return param1 != null && param1.id == 65000002;
      }
      
      public function updateCurrentCategoryBagData() : void
      {
         if(!isDatReady())
         {
            return;
         }
         this.setCellItem(this.curType);
      }
      
      private function mouseClickClearPack(param1:MouseEvent) : void
      {
         if(!UIConfig.isEnableDrag)
         {
            return;
         }
         var _loc2_:ItemEvent = new ItemEvent(ItemEvent.CLEAR_PACK);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function removeDataAll() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.cellArr)
         {
            _loc1_ = int(this.cellArr.length);
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               this.cellArr[_loc2_].removeData();
               _loc2_++;
            }
         }
      }
      
      private function openYaoDianHandler(param1:MouseEvent) : void
      {
         if(API.ui.content.shopWindow)
         {
            API.ui.content.reverseDisplay(UIConfig.SHOP_WINDOW2_F);
         }
         else if(API.waiGuaHandler.isConnected)
         {
            API.client.requestVip_openMedicineForWaSai();
         }
         else if(VIPManager.getInstance().vipLevel >= VIPManager.CANG_KU_LEVEL)
         {
            API.client.requestVip_openMedicine();
         }
         else
         {
            this.showBuyVIPConfirmWindow(param1.target.text);
         }
      }
      
      private function onItemDown(param1:MSpriteEvent) : void
      {
         if(ProposalWindowController.getInstance().isInputYupei || UpdateHunjieWindowController.getInstance().isInputHunjie)
         {
            return;
         }
         this.isShowPopupMenu = false;
         this.downCell = param1.target as ItemWindowCell;
         if(this.dragModel.dragData == null && this.downCell.value)
         {
            this.downCell.addEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove,false,0,true);
         }
      }
      
      private function onItemMove(param1:MSpriteEvent) : void
      {
         if(UIConfig.isEnableDrag)
         {
            this.dragModel.createDragDataProxy(stage,this.downCell.getCellIcon(),this.downCell.value,DragManager.ITEM_WINDOW);
         }
         if(this.popupMenu)
         {
            this.popupMenu.destroy();
            this.popupMenu = null;
         }
         this.downCell.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
      }
      
      private function moveItem() : void
      {
         if(UIConfig.isEnableDrag && this.dragModel.dragData == null && Boolean(this.curCellData))
         {
            Mouse.hide();
            UIConfig.isEnableMove = true;
            this.dragModel.createDragDataProxy(stage,this.curCell.getCellIcon(),this.curCellData,DragManager.ITEM_WINDOW);
         }
      }
      
      private function showDestroyWindow(param1:Object) : void
      {
         this.destroyWindow.setData(param1);
         PopUpMananger.centerWindow(this.destroyWindow,true);
      }
      
      private function openCangKuHandler(param1:MouseEvent) : void
      {
         if(API.ui.content.storageWindow)
         {
            API.ui.content.reverseDisplay(UIConfig.STORAGE_WINDOW2);
         }
         else if(API.waiGuaHandler.isConnected)
         {
            API.client.requestVip_openStoreForWaSai();
         }
         else if(VIPManager.getInstance().vipLevel >= VIPManager.CANG_KU_LEVEL)
         {
            API.client.requestVip_openStore();
         }
         else
         {
            this.showBuyVIPConfirmWindow(param1.target.text);
         }
      }
      
      private function setButtonVisible(param1:Boolean) : void
      {
         this.cangKuBtn.visible = this.yaoDianBtn.visible = param1;
         if(param1)
         {
            this.beanBg.x = this.coinBg.x = this.beanBg1.x = 70;
            this.beanBtn.x = this.coinBtn.x = this.beanBtn1.x = 72;
            this.game_coinLable.x = this.bandMoneyLable.x = this.cashMoneyLable.x = 15;
            this.coinTf.x = this.cashMoneyTf.x = this.bandMoneTf.x = 92;
         }
         else
         {
            this.beanBg.x = this.coinBg.x = this.beanBg1.x = 102;
            this.beanBtn.x = this.coinBtn.x = this.beanBtn1.x = 105;
            this.game_coinLable.x = this.bandMoneyLable.x = this.cashMoneyLable.x = 47;
            this.coinTf.x = this.cashMoneyTf.x = this.bandMoneTf.x = 124;
         }
      }
      
      private function createTabBtn() : void
      {
         var _loc2_:MButton3 = null;
         this.removeTabBtn();
         this.tabBtnArr = [];
         var _loc1_:int = Math.ceil(this.totalCell / 100);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc2_ = new MTabButtonF();
            _loc2_.text = this.tabBtnNames[_loc3_];
            _loc2_.isScale9Grid = false;
            _loc2_.width = UIConfig.btn_width_one;
            _loc2_.x = 17 + _loc3_ * _loc2_.width + 3;
            _loc2_.y = 45;
            addChild(_loc2_);
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickTabBtn);
            this.tabBtnArr.push(_loc2_);
            _loc3_++;
         }
         if(_loc1_ >= 9)
         {
            this.activeBtn.visible = false;
         }
         this.activeBtn.x = this.tabBtnArr[this.tabBtnArr.length - 1].x + this.tabBtnArr[this.tabBtnArr.length - 1].width;
         this.curBtn = this.tabBtnArr[0];
         this.curBtn.enabled = false;
      }
      
      private function initTextField() : void
      {
         title = CN.KEYBOARD_SHORTCUT_KEY_BAG;
         titleTextField.textColor = 15725823;
         titleTextField.filters = BaseUtil.getGlowFilter(0);
         this.splitWindow = new SplitWindow();
         this.destroyWindow = new DestroyWindow();
         closeBtn.x = 613;
         closeBtn.y = 6;
         this.clearPack = new MButtonF();
         this.clearPack.x = 16;
         this.clearPack.isDelay = true;
         this.clearPack.width = UIConfig.btn_width_four;
         this.twoPasswordBtn = new MButtonF();
         this.twoPasswordBtn.x = this.clearPack.x + this.clearPack.width;
         this.twoPasswordBtn.isDelay = true;
         this.twoPasswordBtn.width = UIConfig.btn_width_four;
         this.viewStallListBtn = new MButtonF();
         this.viewStallListBtn.x = this.twoPasswordBtn.x + this.twoPasswordBtn.width;
         this.viewStallListBtn.width = UIConfig.btn_width_four;
         this.viewStallBtn = new MButtonF();
         this.viewStallBtn.x = this.viewStallListBtn.x + this.viewStallListBtn.width;
         this.viewStallBtn.width = UIConfig.btn_width_four;
         this.twoPasswordBtn.y = this.clearPack.y = this.viewStallListBtn.y = this.viewStallBtn.y = 363;
         this.twoPasswordBtn.isScale9Grid = this.clearPack.isScale9Grid = this.viewStallListBtn.isScale9Grid = this.viewStallBtn.isScale9Grid = false;
         addChild(this.clearPack);
         addChild(this.twoPasswordBtn);
         addChild(this.viewStallListBtn);
         addChild(this.viewStallBtn);
         this.clearPack.text = CN.UPDATE_ITMEWINDOW;
         this.twoPasswordBtn.text = LangUtil.get("TWO_PASSWORD_BTN_TEXT");
         this.viewStallListBtn.text = CN.ITMEWINDOW_STALLLIST;
         this.viewStallBtn.text = CN.ITMEWINDOW_STALL;
         this.clearPack.tf.textColor = this.viewStallListBtn.tf.textColor = this.viewStallBtn.tf.textColor = 16577692;
         this.clearPack.tf.filters = this.viewStallListBtn.tf.filters = this.viewStallBtn.tf.filters = BaseUtil.getGlowFilter(6824704);
         this.cellCountTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.cellCountTf,589,47,49,18);
         this.cellCountTf.visible = false;
         this.game_coinLable = BaseUtil.getLabel(CN.ITMEWINDOW_MONEY,16773120);
         this.setTextFieldXYWH(this.game_coinLable,47,398,53,18);
         this.cashMoneyLable = BaseUtil.getLabel(CN.ITMEWINDOW_YUANBAO,16773120);
         this.setTextFieldXYWH(this.cashMoneyLable,47,423,53,18);
         this.bandMoneyLable = BaseUtil.getLabel(CN.ITMEWINDOW_DIANJUAN,16773120);
         this.setTextFieldXYWH(this.bandMoneyLable,47,446,53,18);
         this.coinTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.coinTf,124,398,96,18);
         this.cashMoneyTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.cashMoneyTf,124,422,96,18);
         this.bandMoneTf = BaseUtil.getLabel("",16773120);
         this.setTextFieldXYWH(this.bandMoneTf,124,446,96,18);
         this.setChildIndex(background,0);
         this.setChildIndex(this.cellBackground,1);
         this.updateDisplayList();
      }
      
      private function setTextFieldXYWH(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         param1.adjustContent = false;
         addChild(param1);
      }
      
      private function requestUseItme() : void
      {
         UIConfig.isUseBossJuanzhou = false;
         var _loc1_:ItemEvent = new ItemEvent(ItemEvent.USE);
         _loc1_.data = this.curCellData;
         _loc1_.useAll = this.useAll;
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function initCellCount(param1:int = 30) : void
      {
         var _loc2_:ItemWindowCell = null;
         this.cellArr = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc2_ = new ItemWindowCell();
            if(_loc3_ % 15 != 0)
            {
               _loc2_.x = _loc2_.width * (_loc3_ % 15) + this.hgap * (_loc3_ % 15) + 4;
            }
            else
            {
               _loc2_.x = _loc2_.width * (_loc3_ % 15) + 4;
            }
            if(int(_loc3_ / 15) != 0)
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / 15)) + this.vgap * (int(_loc3_ / 15)) + 4;
            }
            else
            {
               _loc2_.y = _loc2_.height * (int(_loc3_ / 15)) + 4;
            }
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.onItemClick,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_DOWN,this.onItemDown,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_UP,this.onItemUp,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_OUT,this.onItemOut,false,0,true);
            _loc2_.addEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.onItemDoubleClick,false,0,true);
            this.cellContainer.addChild(_loc2_);
            this.cellArr.push(_loc2_);
            _loc3_++;
         }
      }
      
      public function updateSlotData(param1:int, param2:int) : void
      {
         var _loc3_:int = 0;
         if(!isDatReady())
         {
            return;
         }
         if(this.cellArr)
         {
            if(this.curType + 1 != Math.ceil(param1 / 100))
            {
               return;
            }
            _loc3_ = param1 % 100;
            _loc3_ = _loc3_ == 0 ? 29 : _loc3_ - 1;
            if(this.cellArr[_loc3_])
            {
               this.cellArr[_loc3_].setDataCount_ItemWindow(param2);
            }
         }
      }
      
      private function isLingHua(param1:ItemData) : Boolean
      {
         if(param1.hasOwnProperty("plusAttrList"))
         {
            if(Boolean(param1.plusAttrList) && param1.plusAttrList.length > 0)
            {
               return true;
            }
         }
         return false;
      }
      
      private function sureItem(param1:Object) : void
      {
         var _loc2_:ItemEvent = null;
         if(param1 == null)
         {
            return;
         }
         PetManager.getInstance().showUseWindow = !param1;
         _loc2_ = new ItemEvent(ItemEvent.USE);
         _loc2_.data = this.curCellData;
         _loc2_.useAll = this.useAll;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function viewStallHandler(param1:MouseEvent) : void
      {
         if(API.ui.content.myStallWindow)
         {
            API.ui.content.setDOShow(UIConfig.MY_STALL_WINDOW,false);
         }
         else
         {
            API.ui.viewStall(API.dataCenter.stats.id);
         }
      }
      
      private function onClickTabBtn(param1:MouseEvent) : void
      {
         var _loc2_:MButton3 = param1.target as MButton3;
         if(this.curBtn)
         {
            this.curBtn.enabled = true;
         }
         this.curBtn = _loc2_;
         this.curBtn.enabled = false;
         var _loc3_:int = 0;
         while(_loc3_ < this.tabBtnArr.length)
         {
            if(_loc2_.text == this.tabBtnArr[_loc3_].text)
            {
               this.setCellItem(_loc3_);
            }
            _loc3_++;
         }
      }
      
      private function viewStallListHandler(param1:MouseEvent) : void
      {
         if(API.ui.content.stallListWindow)
         {
            API.ui.content.setDOShow(UIConfig.STALL_LIST_WINDOW,false);
         }
         else
         {
            API.ui.content.showStallListWindow();
         }
      }
      
      public function setChoujinagData() : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         var _loc1_:int = StringTool.getBaoXiangItemIdFromType(2);
         var _loc2_:int = StringTool.getBaoXiangItemIdFromType(3);
         var _loc3_:int = StringTool.getBaoXiangItemIdFromType(4);
         switch(this.curCellData.id)
         {
            case _loc1_:
               UIConfig.fudaiType = FudaiType.SONGZI_LAN;
               _loc5_ = true;
               break;
            case _loc2_:
               UIConfig.fudaiType = FudaiType.SONGZI_LV;
               _loc5_ = true;
               break;
            case _loc3_:
               UIConfig.fudaiType = FudaiType.SONGZI_ZI;
               _loc5_ = true;
               break;
            default:
               UIConfig.fudaiType = -1;
               _loc5_ = false;
         }
         if(_loc5_)
         {
            if(!API.ui.content.treasureBoxWindow)
            {
               API.ui.content.showTreasureBoxWindow();
            }
            if(API.ui.content.treasureBoxWindow)
            {
               API.ui.content.treasureBoxWindow.setSongguoCount(true);
            }
         }
         return _loc5_;
      }
      
      private function mouseClickActiveBtn(param1:MouseEvent) : void
      {
         API.ui.content.showEnlargeWindow();
         var _loc2_:int = StringTool.get_FuZhuWuPin_id_beibao_KZF_count(this.tabBtnArr.length - 1);
         if(API.ui.content.enlargeWindow)
         {
            API.ui.content.enlargeWindow.setData(_loc2_,0,this.tabBtnArr.length + 1);
         }
      }
      
      public function setGoldCoin(param1:Number) : void
      {
         param1 = param1 < 0 ? 0 : param1;
         this._goldCoin = param1;
         this.coinTf.text = BaseUtil.formatNumber(param1);
      }
      
      private function dispatchEventUseItem(param1:int) : void
      {
         var _loc2_:ItemEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new ItemEvent(ItemEvent.USE);
            _loc2_.data = this.curCellData;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function setItemCellData() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         this.data = ItemFactory.createInitItems(API.dataCenter.cocoNuts,API.dataCenter.bandMoney,API.dataCenter.commonSlots,API.dataCenter.commonItems);
         this.removeDataAll();
         var _loc1_:Array = this.data.groups[this.curType].items;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = _loc1_[_loc2_];
            if(_loc3_.position >= 0)
            {
               _loc4_ = _loc3_.position % 100;
               _loc4_ = _loc4_ == 0 ? 29 : _loc4_ - 1;
               this.cellArr[_loc4_].setCellValue(_loc3_);
            }
            _loc2_++;
         }
      }
      
      private function onItemUp(param1:MSpriteEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:ItemEvent = null;
         var _loc5_:StorageWindowEvent = null;
         this.isShowPopupMenu = false;
         if(this.downCell)
         {
            this.downCell.removeEventListener(MSpriteEvent.MSPRITE_MOVE,this.onItemMove);
         }
         var _loc2_:int = this.cellArr.indexOf(param1.target);
         if(this.dragModel.dragData != null)
         {
            _loc3_ = this.curType * 100 + _loc2_ + 1;
            this.dragModel.removeDragDataProxy(false);
            if(this.dragModel.dragSource == DragManager.ITEM_WINDOW && this.dragModel.dragData.position != _loc3_)
            {
               _loc4_ = new ItemEvent(ItemEvent.ITEM_DRAG);
               _loc4_.position = _loc3_;
               _loc4_.proxyData = this.dragModel.dragData;
               EventManager.dispatchEvent(_loc4_);
               this.dragModel.removeDragData();
               return;
            }
            if(this.dragModel.dragSource == DragManager.ITEM_WINDOW && this.dragModel.dragData.position == _loc3_)
            {
               this.dragModel.removeDragData();
               this.isShowPopupMenu = false;
               return;
            }
            if(this.dragModel.dragSource == DragManager.EQUIP_WINDOW)
            {
               if(param1.target.getCellValue())
               {
                  if(_loc3_ != -1)
                  {
                     _loc4_ = new ItemEvent(ItemEvent.ITEM_DRAG);
                     _loc4_.position = this.dragModel.dragData.position;
                     _loc4_.proxyData = this.dragModel.dragData;
                     EventManager.dispatchEvent(_loc4_);
                     this.dragModel.removeDragData();
                  }
                  else
                  {
                     this.dragModel.removeDragData();
                     API.ui.content.alertInventoryFull();
                  }
                  return;
               }
               _loc4_ = new ItemEvent(ItemEvent.UNEQUIP);
               _loc4_.src = this.dragModel.dragData.position;
               _loc4_.dst = _loc3_;
               EventManager.dispatchEvent(_loc4_);
               this.dragModel.removeDragData();
               return;
            }
            if(this.dragModel.dragSource == DragManager.STORAGE_WINDOW)
            {
               _loc5_ = new StorageWindowEvent(StorageWindowEvent.ITEM_PLY);
               _loc5_.src = this.dragModel.dragData.position;
               _loc5_.dst = _loc3_;
               EventManager.dispatchEvent(_loc5_);
               this.dragModel.removeDragData();
               return;
            }
            if(this.dragModel.dragSource == DragManager.TRADE_WINDOW)
            {
               this.dragModel.removeDragData();
               return;
            }
            if(this.dragModel.dragSource == DragManager.KEYBOARD_CELL)
            {
               this.dragModel.removeDragData();
            }
            else if(this.dragModel.dragSource == DragManager.KUAFU_WINDOW)
            {
               if(param1.target.getCellValue() == null)
               {
                  API.client.requestWarBag_warToCommon(this.dragModel.dragData.position,_loc3_);
               }
               this.dragModel.removeDragData();
            }
            if(this.dragModel.dragData != null)
            {
               this.dragModel.removeDragData();
            }
         }
      }
      
      private function setHunjieItemData(param1:Object) : Boolean
      {
         if(ProposalWindowController.getInstance().isInputYupei && ItemType.isItemAHunJie(param1.id) && Boolean(param1.isDuijie))
         {
            ProposalWindowController.getInstance().setYupeiItemData(param1);
            ProposalWindowController.getInstance().isInputYupei = false;
            ProposalWindowController.getInstance().hideInputCursor();
            return true;
         }
         if(UpdateHunjieWindowController.getInstance().isInputHunjie && ItemType.isItemAHunJie(param1.id) && Boolean(param1.isDuijie))
         {
            UpdateHunjieWindowController.getInstance().setNextHunjieData(param1);
            UpdateHunjieWindowController.getInstance().isInputHunjie = false;
            UpdateHunjieWindowController.getInstance().hideInputCursor();
            return true;
         }
         if(ProposalWindowController.getInstance().isInputYupei || UpdateHunjieWindowController.getInstance().isInputHunjie)
         {
            if(!ItemType.isItemAHunJie(param1.id) || ItemType.isItemAHunJie(param1.id) && !param1.isDuijie)
            {
               API.ui.content.noticePnl.addNotice(LangUtil.get("DANGQIAN_WUPIN_BUSHI_DINGQINGDUIJIE"));
               return true;
            }
         }
         return false;
      }
      
      private function openMysteryHandler(param1:MouseEvent) : void
      {
         MysteryManager.getInstance().requestOpenMystery();
      }
      
      private function setMouseEvent() : void
      {
         this.activeBtn.addEventListener(MouseEvent.CLICK,this.mouseClickActiveBtn);
         this.clearPack.addEventListener(MouseEvent.CLICK,this.mouseClickClearPack);
         this.twoPasswordBtn.addEventListener(MouseEvent.CLICK,this.mouseClickTwoPassword);
         this.viewStallBtn.addEventListener(MouseEvent.CLICK,this.viewStallHandler,false,0,true);
         this.viewStallListBtn.addEventListener(MouseEvent.CLICK,this.viewStallListHandler,false,0,true);
      }
      
      public function clearSlot(param1:int) : void
      {
         var _loc2_:int = 0;
         if(!isDatReady())
         {
            return;
         }
         if(this.cellArr)
         {
            if(param1 > 0)
            {
               this.showCellCount();
               if(this.curType + 1 != Math.ceil(param1 / 100))
               {
                  return;
               }
               _loc2_ = param1 % 100;
               _loc2_ = _loc2_ == 0 ? 29 : _loc2_ - 1;
               this.cellArr[_loc2_].removeData();
            }
         }
      }
   }
}

